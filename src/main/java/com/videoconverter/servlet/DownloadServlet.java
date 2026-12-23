package com.videoconverter.servlet;

import com.videoconverter.util.FileUtil;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.File;
import java.io.FileInputStream;
import java.io.IOException;
import java.io.OutputStream;

@WebServlet("/download")
public class DownloadServlet extends HttpServlet {
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        HttpSession session = request.getSession();
        File convertedFile = (File) session.getAttribute("convertedFile");
        String targetFormat = (String) session.getAttribute("targetFormat");
        String originalFileName = (String) session.getAttribute("inputFileName");
        boolean preview = "1".equals(request.getParameter("preview"));
        
        System.out.println("=== DownloadServlet doGet STARTED ===");
        System.out.println("Converted file: " + convertedFile);
        
        if (convertedFile == null || !convertedFile.exists()) {
            System.err.println("Converted file not found!");
            response.sendError(HttpServletResponse.SC_NOT_FOUND, "Converted file not found");
            return;
        }
        
        // Create download filename
        String downloadFileName;
        if (originalFileName != null) {
            String baseName = FileUtil.getBaseName(originalFileName);
            downloadFileName = baseName + "_converted." + targetFormat;
        } else {
            downloadFileName = "converted_video." + targetFormat;
        }
        
        System.out.println("Download filename: " + downloadFileName);
        System.out.println("File size: " + convertedFile.length() + " bytes");
        
        // Set response headers
        response.setContentType(FileUtil.getMimeType(targetFormat));
        response.setHeader("Content-Disposition", "attachment; filename=\"" + downloadFileName + "\"");
        response.setHeader("Content-Length", String.valueOf(convertedFile.length()));
        
        // Stream the file
        try (FileInputStream fileInputStream = new FileInputStream(convertedFile);
             OutputStream responseOutputStream = response.getOutputStream()) {
            
            byte[] buffer = new byte[8192];
            int bytesRead;
            while ((bytesRead = fileInputStream.read(buffer)) != -1) {
                responseOutputStream.write(buffer, 0, bytesRead);
            }
            responseOutputStream.flush();
            
            System.out.println("File download completed successfully");
            
            if (!preview) {
                session.removeAttribute("conversionStatus");
                session.removeAttribute("conversionProgress");
                session.removeAttribute("conversionProcessedSeconds");
                session.removeAttribute("conversionDurationSeconds");
                session.removeAttribute("conversionSuccess");
                session.removeAttribute("convertedFile");
                session.removeAttribute("convertedFileSize");
                session.removeAttribute("convertedFileName");
                session.removeAttribute("conversionComplete");
            }
            
            System.out.println("Session cleared after download");
            
        } catch (IOException e) {
            System.err.println("Download error: " + e.getMessage());
            e.printStackTrace();
        }
    }
}