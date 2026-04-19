package com.videoconverter.servlet;

import com.videoconverter.service.VideoConversionService;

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
        String sessionId = session.getId();
        
        // Get file paths from session
        File inputFile = (File) session.getAttribute("inputFile");
        File outputFile = (File) session.getAttribute("outputFile");
        String targetFormat = (String) session.getAttribute("targetFormat");
        String originalFormat = (String) session.getAttribute("originalFormat");
        String inputFileName = (String) session.getAttribute("inputFileName");
        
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
        
        // Store conversion details in a separate map or use a shared object
        // For now, set initial status
        session.setAttribute("conversionStatus", "processing");
        session.setAttribute("conversionProgress", 10);
        
        // Start conversion in background thread
        Thread conversionThread = new Thread(() -> {
            try {
                System.out.println("Starting conversion in background thread for session: " + sessionId);
                
                boolean success = conversionService.convertVideo(
                    inputFile.getAbsolutePath(),
                    outputFile.getAbsolutePath(),
                    targetFormat,
                    sessionId
                );
                
                System.out.println("Background conversion success: " + success);
                
                if (success && outputFile.exists() && outputFile.length() > 0) {
                    // Update session attributes for the specific session
                    HttpSession conversionSession = request.getSession();
                    conversionSession.setAttribute("conversionStatus", "completed");
                    conversionSession.setAttribute("conversionProgress", 100);
                    conversionSession.setAttribute("convertedFile", outputFile);
                    conversionSession.setAttribute("convertedFileName", outputFile.getName());
                    conversionSession.setAttribute("convertedFileSize", outputFile.length());
                    conversionSession.setAttribute("conversionSuccess", true);
                    System.out.println("Session updated with completed status");
                } else {
                    HttpSession conversionSession = request.getSession();
                    conversionSession.setAttribute("conversionStatus", "failed");
                    conversionSession.setAttribute("conversionError", "Conversion failed - output file is empty or missing");
                    conversionSession.setAttribute("conversionSuccess", false);
                    System.out.println("Session updated with failed status");
                }
            } catch (Exception e) {
                System.err.println("Background conversion error: " + e.getMessage());
                e.printStackTrace();
                try {
                    HttpSession conversionSession = request.getSession();
                    conversionSession.setAttribute("conversionStatus", "failed");
                    conversionSession.setAttribute("conversionError", e.getMessage());
                    conversionSession.setAttribute("conversionSuccess", false);
                } catch (Exception ex) {
                    System.err.println("Could not update session: " + ex.getMessage());
                }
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
        Boolean success = (Boolean) session.getAttribute("conversionSuccess");
        
        if (progress == null) progress = 0;
        if (status == null) status = "pending";
        
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        PrintWriter out = response.getWriter();
        
        String json = String.format("{\"progress\": %d, \"status\": \"%s\", \"success\": %s}", 
            progress, status, success != null ? success : false);
        out.print(json);
        out.flush();
        
        System.out.println("GET /convert - returning: " + json);
    }
}