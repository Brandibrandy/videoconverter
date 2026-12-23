package com.videoconverter.servlet;

import com.videoconverter.util.FileUtil;
import com.videoconverter.util.FFmpegUtil;
import org.apache.commons.fileupload.FileUploadBase;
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
import java.util.Locale;
import java.util.List;
import java.util.UUID;

@WebServlet("/upload")
public class UploadServlet extends HttpServlet {
    
    private static final long MAX_FILE_SIZE = 2L * 1024 * 1024 * 1024;
    private static final long MAX_REQUEST_SIZE = MAX_FILE_SIZE + 1024L * 1024;
    private static final int MEMORY_THRESHOLD = 10 * 1024 * 1024;
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        HttpSession session = request.getSession();
        String sessionId = session.getId();
        
        if (!ServletFileUpload.isMultipartContent(request)) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Request is not multipart");
            return;
        }
        
        DiskFileItemFactory factory = new DiskFileItemFactory();
        factory.setSizeThreshold(MEMORY_THRESHOLD);
        factory.setRepository(FileUtil.getTempDirectory());
        
        ServletFileUpload upload = new ServletFileUpload(factory);
        upload.setFileSizeMax(MAX_FILE_SIZE);
        upload.setSizeMax(MAX_REQUEST_SIZE);
        
        try {
            List<FileItem> formItems = upload.parseRequest(request);
            String targetFormat = null;
            FileItem uploadedFile = null;
            
            for (FileItem item : formItems) {
                if (item.isFormField()) {
                    if ("targetFormat".equals(item.getFieldName())) {
                        targetFormat = item.getString().trim().toLowerCase(Locale.ROOT);
                    }
                } else {
                    uploadedFile = item;
                }
            }
            
            if (uploadedFile == null || uploadedFile.getSize() == 0) {
                response.sendError(HttpServletResponse.SC_BAD_REQUEST, "No file uploaded");
                return;
            }
            
            String fileName = new File(uploadedFile.getName()).getName();
            String originalFormat = FileUtil.getFileExtension(fileName).toLowerCase(Locale.ROOT);
            
            if (!FFmpegUtil.isSupportedInputFormat(originalFormat)) {
                response.sendError(HttpServletResponse.SC_BAD_REQUEST, 
                    "Unsupported video format.");
                return;
            }

            if (targetFormat == null || !FFmpegUtil.isSupportedOutputFormat(targetFormat)) {
                response.sendError(HttpServletResponse.SC_BAD_REQUEST,
                    "Choose a supported output format.");
                return;
            }
            
            String uniqueId = UUID.randomUUID().toString();
            String inputFileName = uniqueId + "_original." + originalFormat;
            String outputFileName = uniqueId + "_converted." + targetFormat;
            
            File uploadDir = FileUtil.getUploadDirectory(sessionId);
            File convertedDir = FileUtil.getConvertedDirectory(sessionId);
            
            File inputFile = new File(uploadDir, inputFileName);
            File outputFile = new File(convertedDir, outputFileName);
            
            if (!convertedDir.exists()) {
                convertedDir.mkdirs();
            }
            
            uploadedFile.write(inputFile);
            
            session.setAttribute("inputFile", inputFile);
            session.setAttribute("outputFile", outputFile);
            session.setAttribute("inputFileName", fileName);
            session.setAttribute("originalFormat", originalFormat);
            session.setAttribute("targetFormat", targetFormat);
            session.setAttribute("fileSize", uploadedFile.getSize());
            session.setAttribute("uniqueId", uniqueId);
            
            try {
                String metadata = FFmpegUtil.getVideoMetadata(inputFile.getAbsolutePath());
                session.setAttribute("metadata", metadata);
            } catch (Exception e) {
                // Ignore metadata errors
            }
            
            FileUtil.cleanupOldFiles(sessionId);
            session.setAttribute("uploadSuccess", true);
            
            // IMPORTANT: Redirect back to index.jsp (not convert-status.jsp)
            response.sendRedirect(request.getContextPath() + "/");
            
        } catch (FileUploadBase.SizeLimitExceededException | FileUploadBase.FileSizeLimitExceededException e) {
            response.sendError(HttpServletResponse.SC_REQUEST_ENTITY_TOO_LARGE,
                "The uploaded video exceeds the 2 GB limit.");
        } catch (Exception e) {
            e.printStackTrace();
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR, 
                "The video could not be uploaded. Please try again.");
        }
    }
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        response.sendError(HttpServletResponse.SC_METHOD_NOT_ALLOWED, "GET method not supported");
    }
}