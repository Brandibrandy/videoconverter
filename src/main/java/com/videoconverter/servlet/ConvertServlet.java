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
    private static final ConcurrentHashMap<String, ConversionStatus> conversionStatusMap = new ConcurrentHashMap<>();
    
    static class ConversionStatus {
        boolean isComplete;
        boolean isFailed;
        String outputPath;
        long fileSize;
        String targetFormat;
        String originalFormat;
        String inputFileName;
        
        ConversionStatus() {
            this.isComplete = false;
            this.isFailed = false;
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
        
        File inputFile = (File) session.getAttribute("inputFile");
        File outputFile = (File) session.getAttribute("outputFile");
        String targetFormat = (String) session.getAttribute("targetFormat");
        String originalFormat = (String) session.getAttribute("originalFormat");
        String inputFileName = (String) session.getAttribute("inputFileName");
        
        if (inputFile == null || !inputFile.exists()) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Input file not found");
            return;
        }
        
        if (targetFormat == null) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Target format not specified");
            return;
        }
        
        // Same format - no conversion needed
        if (originalFormat != null && originalFormat.equalsIgnoreCase(targetFormat)) {
            session.setAttribute("conversionComplete", true);
            session.setAttribute("convertedFile", inputFile);
            response.sendRedirect(request.getContextPath() + "/download.jsp");
            return;
        }
        
        // Create status object - initially NOT complete
        ConversionStatus status = new ConversionStatus();
        status.isComplete = false;
        status.isFailed = false;
        status.targetFormat = targetFormat;
        status.originalFormat = originalFormat;
        status.inputFileName = inputFileName;
        conversionStatusMap.put(sessionId, status);
        
        final String finalSessionId = sessionId;
        final File finalOutputFile = outputFile;
        final String finalTargetFormat = targetFormat;
        final String finalInputPath = inputFile.getAbsolutePath();
        final String finalOutputPath = outputFile.getAbsolutePath();
        
        // Start conversion in background thread
        Thread conversionThread = new Thread(() -> {
            try {
                System.out.println("Starting conversion for session: " + finalSessionId);
                
                boolean success = conversionService.convertVideo(
                    finalInputPath, finalOutputPath, finalTargetFormat, finalSessionId);
                
                ConversionStatus currentStatus = conversionStatusMap.get(finalSessionId);
                if (currentStatus != null) {
                    if (success && finalOutputFile.exists() && finalOutputFile.length() > 0) {
                        currentStatus.isComplete = true;
                        currentStatus.isFailed = false;
                        currentStatus.outputPath = finalOutputPath;
                        currentStatus.fileSize = finalOutputFile.length();
                        System.out.println("Conversion COMPLETED for session: " + finalSessionId);
                    } else {
                        currentStatus.isComplete = true;
                        currentStatus.isFailed = true;
                        System.out.println("Conversion FAILED for session: " + finalSessionId);
                    }
                }
            } catch (Exception e) {
                ConversionStatus currentStatus = conversionStatusMap.get(finalSessionId);
                if (currentStatus != null) {
                    currentStatus.isComplete = true;
                    currentStatus.isFailed = true;
                }
            }
        });
        conversionThread.start();
        
        // Redirect to status page - NO RESPONSE until complete
        response.sendRedirect(request.getContextPath() + "/convert-status.jsp");
    }
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        HttpSession session = request.getSession();
        String sessionId = session.getId();
        
        // Get status from map
        ConversionStatus status = conversionStatusMap.get(sessionId);
        
        // If no status yet, don't return anything - just wait (long polling)
        if (status == null || !status.isComplete) {
            // Wait for completion with timeout
            long startTime = System.currentTimeMillis();
            long timeout = 300000; // 5 minutes max wait
            
            while (status == null || !status.isComplete) {
                // Check if timed out
                if (System.currentTimeMillis() - startTime > timeout) {
                    response.setContentType("application/json");
                    PrintWriter out = response.getWriter();
                    out.print("{\"complete\": true, \"success\": false, \"error\": \"timeout\"}");
                    out.flush();
                    return;
                }
                
                // Wait a bit before checking again
                try {
                    Thread.sleep(1000);
                } catch (InterruptedException e) {
                    break;
                }
                
                // Check again
                status = conversionStatusMap.get(sessionId);
            }
        }
        
        // Now conversion is complete - return result
        response.setContentType("application/json");
        PrintWriter out = response.getWriter();
        
        if (status != null && status.isComplete) {
            if (!status.isFailed && status.outputPath != null) {
                File outputFile = new File(status.outputPath);
                if (outputFile.exists()) {
                    // Store in session for download
                    session.setAttribute("convertedFile", outputFile);
                    session.setAttribute("convertedFileSize", status.fileSize);
                    session.setAttribute("convertedFileName", outputFile.getName());
                    session.setAttribute("targetFormat", status.targetFormat);
                    session.setAttribute("originalFormat", status.originalFormat);
                    session.setAttribute("inputFileName", status.inputFileName);
                    session.setAttribute("conversionComplete", true);
                    
                    out.print("{\"complete\": true, \"success\": true}");
                    System.out.println("Conversion SUCCESS - returning to client for session: " + sessionId);
                } else {
                    out.print("{\"complete\": true, \"success\": false}");
                }
            } else {
                out.print("{\"complete\": true, \"success\": false}");
            }
        } else {
            out.print("{\"complete\": true, \"success\": false}");
        }
        
        out.flush();
        
        // Clean up after returning
        conversionStatusMap.remove(sessionId);
    }
}