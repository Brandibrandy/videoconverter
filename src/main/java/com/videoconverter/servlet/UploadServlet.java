package com.videoconverter.servlet;

import com.videoconverter.util.FileUtil;
import com.videoconverter.util.FFmpegUtil;
import org.apache.commons.fileupload.FileItem;
import org.apache.commons.fileupload.disk.DiskFileItemFactory;
import org.apache.commons.fileupload.servlet.ServletFileUpload;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.File;
import java.io.IOException;
import java.util.List;
import java.util.UUID;

@WebServlet("/upload")
public class UploadServlet extends HttpServlet {
    
    private static final int MAX_FILE_SIZE = 500 * 1024 * 1024; // 500MB
    private static final int MEMORY_THRESHOLD = 10 * 1024 * 1024; // 10MB
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        HttpSession session = request.getSession();
        String sessionId = session.getId();
        
        // Check if request contains multipart content
        if (!ServletFileUpload.isMultipartContent(request)) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Request is not multipart");
            return;
        }
        
        // Configure upload settings
        DiskFileItemFactory factory = new DiskFileItemFactory();
        factory.setSizeThreshold(MEMORY_THRESHOLD);
        factory.setRepository(FileUtil.getTempDirectory());
        
        ServletFileUpload upload = new ServletFileUpload(factory);
        upload.setFileSizeMax(MAX_FILE_SIZE);
        upload.setSizeMax(MAX_FILE_SIZE);
        
        try {
            // Parse request
            List<FileItem> formItems = upload.parseRequest(request);
            String targetFormat = null;
            FileItem uploadedFile = null;
            
            for (FileItem item : formItems) {
                if (item.isFormField()) {
                    if ("targetFormat".equals(item.getFieldName())) {
                        targetFormat = item.getString();
                    }
                } else {
                    uploadedFile = item;
                }
            }
            
            if (uploadedFile == null || uploadedFile.getSize() == 0) {
                response.sendError(HttpServletResponse.SC_BAD_REQUEST, "No file uploaded");
                return;
            }
            
            // Validate target format
            if (targetFormat == null || targetFormat.isEmpty()) {
                response.sendError(HttpServletResponse.SC_BAD_REQUEST, "No target format selected");
                return;
            }
            
            // Validate file type
            String fileName = new File(uploadedFile.getName()).getName();
            String originalFormat = FileUtil.getFileExtension(fileName).toLowerCase();
            
            if (!FFmpegUtil.isSupportedInputFormat(originalFormat)) {
                response.sendError(HttpServletResponse.SC_BAD_REQUEST, 
                    "Unsupported file format: " + originalFormat);
                return;
            }
            
            if (!FFmpegUtil.isSupportedOutputFormat(targetFormat)) {
                response.sendError(HttpServletResponse.SC_BAD_REQUEST, 
                    "Unsupported output format: " + targetFormat);
                return;
            }
            
            // Generate unique filenames
            String uniqueId = UUID.randomUUID().toString();
            String inputFileName = uniqueId + "_original." + originalFormat;
            String outputFileName = uniqueId + "_converted." + targetFormat;
            
            // Get directories (they will be created automatically)
            File uploadDir = FileUtil.getUploadDirectory(sessionId);
            File convertedDir = FileUtil.getConvertedDirectory(sessionId);
            
            File inputFile = new File(uploadDir, inputFileName);
            File outputFile = new File(convertedDir, outputFileName);
            
            // CRITICAL: Ensure output directory exists before conversion
            if (!convertedDir.exists()) {
                boolean created = convertedDir.mkdirs();
                System.out.println("Created converted directory: " + convertedDir.getAbsolutePath() + " - Success: " + created);
            }
            
            // Save uploaded file
            uploadedFile.write(inputFile);
            System.out.println("File uploaded successfully to: " + inputFile.getAbsolutePath());
            System.out.println("Output will be saved to: " + outputFile.getAbsolutePath());
            System.out.println("File size: " + uploadedFile.getSize() + " bytes");
            System.out.println("Target format: " + targetFormat);
            
            // Store file info in session
            session.setAttribute("inputFile", inputFile);
            session.setAttribute("outputFile", outputFile);
            session.setAttribute("inputFileName", fileName);
            session.setAttribute("originalFormat", originalFormat);
            session.setAttribute("targetFormat", targetFormat);
            session.setAttribute("fileSize", uploadedFile.getSize());
            session.setAttribute("uniqueId", uniqueId);
            
            // Get video metadata (optional, catch error if fails)
            try {
                String metadata = FFmpegUtil.getVideoMetadata(inputFile.getAbsolutePath());
                session.setAttribute("metadata", metadata);
            } catch (Exception e) {
                System.out.println("Could not get metadata: " + e.getMessage());
            }
            
            // Clean up temporary files from previous conversions
            FileUtil.cleanupOldFiles(sessionId);
            
            // Redirect to convert-status page
            session.setAttribute("uploadSuccess", true);
            response.sendRedirect(request.getContextPath() + "/convert-status.jsp");
            
        } catch (Exception e) {
            e.printStackTrace();
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR, 
                "Upload failed: " + e.getMessage());
        }
    }
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        response.sendError(HttpServletResponse.SC_METHOD_NOT_ALLOWED, "GET method not supported");
    }
}