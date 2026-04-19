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
        String convertedFileName = (String) session.getAttribute("convertedFileName");
        
        if (convertedFile == null || !convertedFile.exists()) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND, "Converted file not found");
            return;
        }
        
        // Get original file name without extension and add new extension
        String originalFileName = (String) session.getAttribute("inputFileName");
        String targetFormat = (String) session.getAttribute("targetFormat");
        
        String downloadFileName;
        if (originalFileName != null) {
            String baseName = FileUtil.getBaseName(originalFileName);
            downloadFileName = baseName + "_converted." + targetFormat;
        } else {
            downloadFileName = convertedFileName;
        }
        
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
            
        } catch (IOException e) {
            e.printStackTrace();
        }
    }
}