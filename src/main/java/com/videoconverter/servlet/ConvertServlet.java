package com.videoconverter.servlet;

import com.google.gson.JsonObject;
import com.videoconverter.service.VideoConversionService;
import com.videoconverter.util.JsonUtil;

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
            session.setAttribute("conversionStatus", "completed");
            session.setAttribute("conversionProgress", 100);
            session.setAttribute("conversionSuccess", true);
            session.setAttribute("conversionProcessedSeconds", 0.0d);
            session.setAttribute("conversionDurationSeconds", 0.0d);
            session.setAttribute("convertedFile", inputFile);
            session.setAttribute("convertedFileName", inputFile.getName());
            session.setAttribute("convertedFileSize", inputFile.length());
            response.setContentType("application/json");
            PrintWriter out = response.getWriter();
            out.print("{\"success\": true}");
            out.flush();
            return;
        }
        
        // Start conversion in background thread
        final HttpSession finalSession = session;
        final File finalOutputFile = outputFile;
        final String finalTargetFormat = targetFormat;
        final String finalInputPath = inputFile.getAbsolutePath();
        final String finalOutputPath = outputFile.getAbsolutePath();
        final double finalDurationSeconds = getDurationSeconds(session);

        session.setAttribute("conversionStatus", "processing");
        session.setAttribute("conversionProgress", 0);
        session.setAttribute("conversionSuccess", false);
        session.removeAttribute("conversionError");
        session.setAttribute("conversionProcessedSeconds", 0.0d);
        session.setAttribute("conversionDurationSeconds", finalDurationSeconds);
        
        Thread conversionThread = new Thread(() -> {
            try {
                System.out.println("Starting conversion in background thread...");
                
                boolean success = conversionService.convertVideo(
                    finalInputPath,
                    finalOutputPath,
                    finalTargetFormat,
                    finalSession.getId(),
                    finalDurationSeconds,
                    (processedTimeMicros, durationSeconds) -> {
                        double processedSeconds = processedTimeMicros / 1_000_000d;
                        finalSession.setAttribute("conversionProcessedSeconds", processedSeconds);
                        finalSession.setAttribute("conversionDurationSeconds", durationSeconds);
                        int progress = durationSeconds > 0
                            ? (int) Math.floor(processedSeconds / durationSeconds * 100)
                            : 0;
                        finalSession.setAttribute("conversionProgress", Math.min(99, Math.max(0, progress)));
                    }
                );
                
                System.out.println("Background conversion success: " + success);
                
                if (success && finalOutputFile.exists() && finalOutputFile.length() > 0) {
                    finalSession.setAttribute("conversionStatus", "completed");
                    finalSession.setAttribute("conversionProgress", 100);
                    if (finalDurationSeconds > 0) {
                        finalSession.setAttribute("conversionProcessedSeconds", finalDurationSeconds);
                    }
                    finalSession.setAttribute("convertedFile", finalOutputFile);
                    finalSession.setAttribute("convertedFileName", finalOutputFile.getName());
                    finalSession.setAttribute("convertedFileSize", finalOutputFile.length());
                    finalSession.setAttribute("conversionSuccess", true);
                    System.out.println("Conversion completed successfully!");
                } else {
                    finalSession.setAttribute("conversionStatus", "failed");
                    finalSession.setAttribute("conversionError", "Conversion failed - output file is empty or missing");
                    finalSession.setAttribute("conversionSuccess", false);
                    System.out.println("Conversion failed!");
                }
            } catch (Exception e) {
                System.err.println("Background conversion error: " + e.getMessage());
                e.printStackTrace();
                finalSession.setAttribute("conversionStatus", "failed");
                finalSession.setAttribute("conversionError", e.getMessage());
                finalSession.setAttribute("conversionSuccess", false);
            }
        });
        conversionThread.start();
        
        // Return immediate response that conversion started
        response.setContentType("application/json");
        PrintWriter out = response.getWriter();
        out.print("{\"started\": true}");
        out.flush();
    }
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        HttpSession session = request.getSession();
        Integer progress = (Integer) session.getAttribute("conversionProgress");
        String status = (String) session.getAttribute("conversionStatus");
        Boolean success = (Boolean) session.getAttribute("conversionSuccess");
        Object processedValue = session.getAttribute("conversionProcessedSeconds");
        Object durationValue = session.getAttribute("conversionDurationSeconds");
        
        if (progress == null) progress = 0;
        if (status == null) status = "pending";
        if (success == null) success = false;
        double processedSeconds = processedValue instanceof Number
            ? ((Number) processedValue).doubleValue() : 0d;
        double durationSeconds = durationValue instanceof Number
            ? ((Number) durationValue).doubleValue() : 0d;
        
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        PrintWriter out = response.getWriter();
        
        JsonObject json = new JsonObject();
        json.addProperty("progress", progress);
        json.addProperty("status", status);
        json.addProperty("success", success);
        json.addProperty("processedSeconds", processedSeconds);
        json.addProperty("durationSeconds", durationSeconds);
        out.print(json.toString());
        out.flush();
        
        System.out.println("GET /convert - returning: {\"progress\": " + progress + ", \"status\": \"" + status + "\", \"success\": " + success + "}");
    }

    private double getDurationSeconds(HttpSession session) {
        Object metadataValue = session.getAttribute("metadata");
        if (!(metadataValue instanceof String)) return 0d;

        try {
            JsonObject metadata = JsonUtil.parseJson((String) metadataValue);
            JsonObject format = metadata.getAsJsonObject("format");
            if (format == null || !format.has("duration") || format.get("duration").isJsonNull()) return 0d;
            double durationSeconds = format.get("duration").getAsDouble();
            return Double.isFinite(durationSeconds) && durationSeconds > 0 ? durationSeconds : 0d;
        } catch (RuntimeException e) {
            System.err.println("Video duration unavailable for progress display: " + e.getMessage());
            return 0d;
        }
    }
}