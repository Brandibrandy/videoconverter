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
import java.util.concurrent.ConcurrentHashMap;

@WebServlet("/convert")
public class ConvertServlet extends HttpServlet {
    
    private VideoConversionService conversionService;
    // Store conversion status separately to avoid session issues
    private static final ConcurrentHashMap<String, ConversionStatus> conversionStatusMap = new ConcurrentHashMap<>();
    
    static class ConversionStatus {
        int progress;
        String status;
        boolean success;
        String outputPath;
        long fileSize;
        
        ConversionStatus() {
            this.progress = 0;
            this.status = "pending";
            this.success = false;
        }
    }
    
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
        
        // Create status object for this session
        ConversionStatus status = new ConversionStatus();
        status.status = "processing";
        status.progress = 10;
        conversionStatusMap.put(sessionId, status);
        
        // Store conversion details in session for later retrieval
        session.setAttribute("conversionStatus", "processing");
        session.setAttribute("conversionProgress", 10);
        session.setAttribute("targetFormat", targetFormat);
        session.setAttribute("inputFileName", inputFileName);
        
        final String finalSessionId = sessionId;
        final File finalOutputFile = outputFile;
        final String finalTargetFormat = targetFormat;
        final String finalInputPath = inputFile.getAbsolutePath();
        final String finalOutputPath = outputFile.getAbsolutePath();
        
        // Start conversion in background thread
        Thread conversionThread = new Thread(() -> {
            try {
                System.out.println("Starting conversion in background thread for session: " + finalSessionId);
                
                boolean success = conversionService.convertVideo(
                    finalInputPath,
                    finalOutputPath,
                    finalTargetFormat,
                    finalSessionId
                );
                
                System.out.println("Background conversion success: " + success);
                
                ConversionStatus currentStatus = conversionStatusMap.get(finalSessionId);
                if (currentStatus != null) {
                    if (success && finalOutputFile.exists() && finalOutputFile.length() > 0) {
                        currentStatus.status = "completed";
                        currentStatus.progress = 100;
                        currentStatus.success = true;
                        currentStatus.outputPath = finalOutputPath;
                        currentStatus.fileSize = finalOutputFile.length();
                        System.out.println("Status updated to completed");
                    } else {
                        currentStatus.status = "failed";
                        currentStatus.success = false;
                        System.out.println("Status updated to failed");
                    }
                }
                
                // Also try to update session (may or may not work)
                try {
                    HttpSession sessionUpdate = request.getSession();
                    if (success && finalOutputFile.exists() && finalOutputFile.length() > 0) {
                        sessionUpdate.setAttribute("conversionStatus", "completed");
                        sessionUpdate.setAttribute("conversionProgress", 100);
                        sessionUpdate.setAttribute("convertedFile", finalOutputFile);
                        sessionUpdate.setAttribute("convertedFileName", finalOutputFile.getName());
                        sessionUpdate.setAttribute("convertedFileSize", finalOutputFile.length());
                        sessionUpdate.setAttribute("conversionSuccess", true);
                    } else {
                        sessionUpdate.setAttribute("conversionStatus", "failed");
                        sessionUpdate.setAttribute("conversionError", "Conversion failed");
                        sessionUpdate.setAttribute("conversionSuccess", false);
                    }
                } catch (Exception e) {
                    System.out.println("Could not update session directly: " + e.getMessage());
                }
                
            } catch (Exception e) {
                System.err.println("Background conversion error: " + e.getMessage());
                e.printStackTrace();
                
                ConversionStatus currentStatus = conversionStatusMap.get(finalSessionId);
                if (currentStatus != null) {
                    currentStatus.status = "failed";
                    currentStatus.success = false;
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
        String sessionId = session.getId();
        
        // Try to get status from session first
        String status = (String) session.getAttribute("conversionStatus");
        Integer progress = (Integer) session.getAttribute("conversionProgress");
        Boolean success = (Boolean) session.getAttribute("conversionSuccess");
        
        // If not in session, try the map
        if (status == null) {
            ConversionStatus mapStatus = conversionStatusMap.get(sessionId);
            if (mapStatus != null) {
                status = mapStatus.status;
                progress = mapStatus.progress;
                success = mapStatus.success;
                
                // Also update session if needed
                if ("completed".equals(status)) {
                    session.setAttribute("conversionStatus", status);
                    session.setAttribute("conversionProgress", progress);
                    session.setAttribute("conversionSuccess", success);
                    
                    // Also store file info if available
                    if (mapStatus.outputPath != null) {
                        File outputFile = new File(mapStatus.outputPath);
                        session.setAttribute("convertedFile", outputFile);
                        session.setAttribute("convertedFileSize", mapStatus.fileSize);
                    }
                }
            }
        }
        
        if (progress == null) progress = 0;
        if (status == null) status = "pending";
        if (success == null) success = false;
        
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        PrintWriter out = response.getWriter();
        
        String json = String.format("{\"progress\": %d, \"status\": \"%s\", \"success\": %s}", 
            progress, status, success);
        out.print(json);
        out.flush();
        
        System.out.println("GET /convert - returning: " + json);
    }
}