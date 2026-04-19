package com.videoconverter.servlet;

import com.videoconverter.service.VideoConversionService;
import com.videoconverter.util.FileUtil;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.File;
import java.io.IOException;
import java.io.PrintWriter;

@WebServlet("/convert")
public class ConvertServlet extends HttpServlet {
    
    private VideoConversionService conversionService;
    
    @Override
    public void init() throws ServletException {
        super.init();
        conversionService = new VideoConversionService();
    }
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        System.out.println("=== ConvertServlet doPost STARTED ===");
        
        HttpSession session = request.getSession();
        
        // Get file paths from session
        File inputFile = (File) session.getAttribute("inputFile");
        File outputFile = (File) session.getAttribute("outputFile");
        String targetFormat = (String) session.getAttribute("targetFormat");
        String originalFormat = (String) session.getAttribute("originalFormat");
        
        System.out.println("Input file: " + inputFile);
        System.out.println("Output file: " + outputFile);
        System.out.println("Target format: " + targetFormat);
        System.out.println("Original format: " + originalFormat);
        
        if (inputFile == null || !inputFile.exists()) {
            System.err.println("Input file not found: " + inputFile);
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Input file not found");
            return;
        }
        
        if (targetFormat == null) {
            System.err.println("Target format not specified");
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Target format not specified");
            return;
        }
        
        // Check if conversion is needed
        if (originalFormat != null && originalFormat.equalsIgnoreCase(targetFormat)) {
            System.out.println("Same format, no conversion needed");
            session.setAttribute("conversionNeeded", false);
            session.setAttribute("convertedFile", inputFile);
            session.setAttribute("conversionStatus", "completed");
            session.setAttribute("conversionProgress", 100);
            response.sendRedirect(request.getContextPath() + "/download.jsp");
            return;
        }
        
        // Start conversion in background thread to avoid timeout
        final HttpSession finalSession = session;
        Thread conversionThread = new Thread(() -> {
            try {
                System.out.println("Starting conversion in background thread...");
                finalSession.setAttribute("conversionStatus", "processing");
                finalSession.setAttribute("conversionProgress", 10);
                
                boolean success = conversionService.convertVideo(
                    inputFile.getAbsolutePath(),
                    outputFile.getAbsolutePath(),
                    targetFormat,
                    finalSession.getId()
                );
                
                System.out.println("Background conversion success: " + success);
                
                if (success && outputFile.exists() && outputFile.length() > 0) {
                    finalSession.setAttribute("conversionStatus", "completed");
                    finalSession.setAttribute("conversionProgress", 100);
                    finalSession.setAttribute("convertedFile", outputFile);
                    finalSession.setAttribute("convertedFileName", outputFile.getName());
                    finalSession.setAttribute("convertedFileSize", outputFile.length());
                } else {
                    finalSession.setAttribute("conversionStatus", "failed");
                    finalSession.setAttribute("conversionError", "Conversion failed - output file is empty or missing");
                }
            } catch (Exception e) {
                System.err.println("Background conversion error: " + e.getMessage());
                e.printStackTrace();
                finalSession.setAttribute("conversionStatus", "failed");
                finalSession.setAttribute("conversionError", e.getMessage());
            }
        });
        conversionThread.start();
        
        // Immediately redirect to status page
        response.sendRedirect(request.getContextPath() + "/convert-status.jsp");
    }
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        HttpSession session = request.getSession();
        Integer progress = (Integer) session.getAttribute("conversionProgress");
        String status = (String) session.getAttribute("conversionStatus");
        
        if (progress == null) progress = 0;
        if (status == null) status = "pending";
        
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        PrintWriter out = response.getWriter();
        
        String json = String.format("{\"progress\": %d, \"status\": \"%s\"}", progress, status);
        out.print(json);
        out.flush();
        
        System.out.println("GET /convert - returning: " + json);
    }
}