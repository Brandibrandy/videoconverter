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
        long startTime;
        
        ConversionStatus() {
            this.isComplete = false;
            this.isFailed = false;
            this.startTime = System.currentTimeMillis();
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
        
        HttpSession session = request.getSession();
        String sessionId = session.getId();
        
        File inputFile = (File) session.getAttribute("inputFile");
        File outputFile = (File) session.getAttribute("outputFile");
        String targetFormat = (String) session.getAttribute("targetFormat");
        String originalFormat = (String) session.getAttribute("originalFormat");
        String inputFileName = (String) session.getAttribute("inputFileName");
        
        System.out.println("[ConvertServlet] POST received for session: " + sessionId);
        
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
            response.sendRedirect(request.getContextPath() + "/");
            return;
        }
        
        // Create status object
        ConversionStatus status = new ConversionStatus();
        status.targetFormat = targetFormat;
        status.originalFormat = originalFormat;
        status.inputFileName = inputFileName;
        conversionStatusMap.put(sessionId, status);
        
        System.out.println("[ConvertServlet] Starting conversion for session: " + sessionId);
        
        final String finalSessionId = sessionId;
        final File finalOutputFile = outputFile;
        final String finalTargetFormat = targetFormat;
        final String finalInputPath = inputFile.getAbsolutePath();
        final String finalOutputPath = outputFile.getAbsolutePath();
        
        // Start conversion in background thread
        Thread conversionThread = new Thread(() -> {
            try {
                System.out.println("[ConvertServlet] Conversion thread started for: " + finalSessionId);
                long start = System.currentTimeMillis();
                
                boolean success = conversionService.convertVideo(
                    finalInputPath, finalOutputPath, finalTargetFormat, finalSessionId);
                
                long elapsed = System.currentTimeMillis() - start;
                System.out.println("[ConvertServlet] Conversion completed in " + elapsed + "ms, success=" + success + " for: " + finalSessionId);
                
                ConversionStatus currentStatus = conversionStatusMap.get(finalSessionId);
                if (currentStatus != null) {
                    if (success && finalOutputFile.exists() && finalOutputFile.length() > 0) {
                        currentStatus.isComplete = true;
                        currentStatus.isFailed = false;
                        currentStatus.outputPath = finalOutputPath;
                        currentStatus.fileSize = finalOutputFile.length();
                        System.out.println("[ConvertServlet] Status set to COMPLETE for: " + finalSessionId);
                    } else {
                        currentStatus.isComplete = true;
                        currentStatus.isFailed = true;
                        System.out.println("[ConvertServlet] Status set to FAILED for: " + finalSessionId);
                    }
                }
            } catch (Exception e) {
                System.err.println("[ConvertServlet] Conversion error: " + e.getMessage());
                ConversionStatus currentStatus = conversionStatusMap.get(finalSessionId);
                if (currentStatus != null) {
                    currentStatus.isComplete = true;
                    currentStatus.isFailed = true;
                }
            }
        });
        conversionThread.start();
        
        // Send immediate response to let client know conversion started
        response.setContentType("application/json");
        PrintWriter out = response.getWriter();
        out.print("{\"started\": true}");
        out.flush();
    }
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        HttpSession session = request.getSession();
        String sessionId = session.getId();
        
        // Get status from map
        ConversionStatus status = conversionStatusMap.get(sessionId);
        
        if (status == null) {
            // No conversion found
            response.setContentType("application/json");
            PrintWriter out = response.getWriter();
            out.print("{\"success\": false, \"error\": \"no_conversion\"}");
            out.flush();
            return;
        }
        
        // Calculate elapsed time
        long elapsed = (System.currentTimeMillis() - status.startTime) / 1000;
        
        if (!status.isComplete) {
            // Still converting - return progress info
            response.setContentType("application/json");
            PrintWriter out = response.getWriter();
            out.print("{\"complete\": false, \"elapsed\": " + elapsed + "}");
            out.flush();
            return;
        }
        
        // Conversion is complete - return result
        response.setContentType("application/json");
        PrintWriter out = response.getWriter();
        
        if (!status.isFailed && status.outputPath != null) {
            File outputFile = new File(status.outputPath);
            if (outputFile.exists()) {
                session.setAttribute("convertedFile", outputFile);
                session.setAttribute("convertedFileSize", status.fileSize);
                session.setAttribute("convertedFileName", outputFile.getName());
                session.setAttribute("targetFormat", status.targetFormat);
                session.setAttribute("originalFormat", status.originalFormat);
                session.setAttribute("inputFileName", status.inputFileName);
                session.setAttribute("conversionComplete", true);
                
                System.out.println("[ConvertServlet] Returning SUCCESS for session: " + sessionId);
                out.print("{\"success\": true, \"elapsed\": " + elapsed + "}");
            } else {
                out.print("{\"success\": false, \"error\": \"file_not_found\"}");
            }
        } else {
            out.print("{\"success\": false, \"error\": \"conversion_failed\"}");
        }
        
        out.flush();
        
        // Clean up after 5 seconds
        new Thread(() -> {
            try { Thread.sleep(5000); } catch (InterruptedException e) {}
            conversionStatusMap.remove(sessionId);
        }).start();
    }
}