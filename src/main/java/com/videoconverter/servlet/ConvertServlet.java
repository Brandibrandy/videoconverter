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
        
        // Create status object
        ConversionStatus status = new ConversionStatus();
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
                boolean success = conversionService.convertVideo(
                    finalInputPath, finalOutputPath, finalTargetFormat, finalSessionId);
                
                ConversionStatus currentStatus = conversionStatusMap.get(finalSessionId);
                if (currentStatus != null) {
                    if (success && finalOutputFile.exists() && finalOutputFile.length() > 0) {
                        currentStatus.isComplete = true;
                        currentStatus.isFailed = false;
                        currentStatus.outputPath = finalOutputPath;
                        currentStatus.fileSize = finalOutputFile.length();
                    } else {
                        currentStatus.isComplete = true;
                        currentStatus.isFailed = true;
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
        
        // Redirect to status page
        response.sendRedirect(request.getContextPath() + "/convert-status.jsp");
    }
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        HttpSession session = request.getSession();
        String sessionId = session.getId();
        
        // Get status from map
        ConversionStatus status = conversionStatusMap.get(sessionId);
        
        // HOLD THE REQUEST until conversion is complete
        while (status == null || !status.isComplete) {
            try {
                Thread.sleep(500);
            } catch (InterruptedException e) {
                break;
            }
            status = conversionStatusMap.get(sessionId);
        }
        
        // Now conversion is complete - return ONLY the result
        response.setContentType("application/json");
        PrintWriter out = response.getWriter();
        
        if (status != null && !status.isFailed && status.outputPath != null) {
            File outputFile = new File(status.outputPath);
            if (outputFile.exists()) {
                session.setAttribute("convertedFile", outputFile);
                session.setAttribute("convertedFileSize", status.fileSize);
                session.setAttribute("convertedFileName", outputFile.getName());
                session.setAttribute("targetFormat", status.targetFormat);
                session.setAttribute("originalFormat", status.originalFormat);
                session.setAttribute("inputFileName", status.inputFileName);
                session.setAttribute("conversionComplete", true);
                
                out.print("{\"success\": true}");
            } else {
                out.print("{\"success\": false}");
            }
        } else {
            out.print("{\"success\": false}");
        }
        
        out.flush();
        
        // Clean up
        conversionStatusMap.remove(sessionId);
    }
}