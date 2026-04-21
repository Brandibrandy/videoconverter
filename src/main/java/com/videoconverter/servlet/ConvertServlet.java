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
                        currentStatus.isComplete = false;
                        currentStatus.isFailed = true;
                        System.out.println("Conversion FAILED for session: " + finalSessionId);
                    }
                }
            } catch (Exception e) {
                ConversionStatus currentStatus = conversionStatusMap.get(finalSessionId);
                if (currentStatus != null) {
                    currentStatus.isComplete = false;
                    currentStatus.isFailed = true;
                }
            }
        });
        conversionThread.start();
        
        // Redirect to status page - NO PROGRESS, just waiting
        response.sendRedirect(request.getContextPath() + "/convert-status.jsp");
    }
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        HttpSession session = request.getSession();
        String sessionId = session.getId();
        
        // Get status from map
        ConversionStatus status = conversionStatusMap.get(sessionId);
        
        boolean isComplete = false;
        boolean isFailed = false;
        String outputPath = null;
        long fileSize = 0;
        
        if (status != null) {
            isComplete = status.isComplete;
            isFailed = status.isFailed;
            outputPath = status.outputPath;
            fileSize = status.fileSize;
            
            // If conversion is complete, store in session for download
            if (isComplete && outputPath != null) {
                File outputFile = new File(outputPath);
                if (outputFile.exists()) {
                    session.setAttribute("convertedFile", outputFile);
                    session.setAttribute("convertedFileSize", fileSize);
                    session.setAttribute("convertedFileName", outputFile.getName());
                    session.setAttribute("targetFormat", status.targetFormat);
                    session.setAttribute("originalFormat", status.originalFormat);
                    session.setAttribute("inputFileName", status.inputFileName);
                    session.setAttribute("conversionComplete", true);
                }
            }
        }
        
        response.setContentType("application/json");
        PrintWriter out = response.getWriter();
        
        // Only return meaningful response
        String json;
        if (isComplete) {
            json = "{\"complete\": true, \"success\": true}";
        } else if (isFailed) {
            json = "{\"complete\": true, \"success\": false}";
        } else {
            json = "{\"complete\": false}";
        }
        
        out.print(json);
        out.flush();
        System.out.println("GET /convert - returning: " + json);
    }
}