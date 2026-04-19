package com.videoconverter.service;

import com.videoconverter.util.FFmpegUtil;

import java.io.BufferedReader;
import java.io.File;
import java.io.InputStreamReader;
import java.util.concurrent.TimeUnit;

public class VideoConversionService {
    
    private static final int CONVERSION_TIMEOUT_SECONDS = 300; // 5 minutes
    
    public boolean convertVideo(String inputPath, String outputPath, String targetFormat, String sessionId) {
        
        // Build FFmpeg command based on target format
        String[] command = buildFFmpegCommand(inputPath, outputPath, targetFormat);
        
        if (command == null) {
            return false;
        }
        
        ProcessBuilder processBuilder = new ProcessBuilder(command);
        processBuilder.redirectErrorStream(true);
        
        try {
            Process process = processBuilder.start();
            
            // Monitor progress in separate thread
            ProgressMonitor monitor = new ProgressMonitor(process, sessionId);
            Thread monitorThread = new Thread(monitor);
            monitorThread.start();
            
            boolean finished = process.waitFor(CONVERSION_TIMEOUT_SECONDS, TimeUnit.SECONDS);
            
            if (!finished) {
                process.destroyForcibly();
                return false;
            }
            
            int exitCode = process.exitValue();
            
            // Check if output file exists and has content
            File outputFile = new File(outputPath);
            return exitCode == 0 && outputFile.exists() && outputFile.length() > 0;
            
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }
    
    private String[] buildFFmpegCommand(String inputPath, String outputPath, String format) {
        
        String formatLower = format.toLowerCase();
        
        switch (formatLower) {
            case "mp4":
                return new String[]{
                    "ffmpeg", "-i", inputPath,
                    "-c:v", "libx264", "-c:a", "aac",
                    "-movflags", "+faststart",
                    "-y", outputPath
                };
                
            case "mov":
                return new String[]{
                    "ffmpeg", "-i", inputPath,
                    "-c:v", "libx264", "-c:a", "aac",
                    "-y", outputPath
                };
                
            case "avi":
                return new String[]{
                    "ffmpeg", "-i", inputPath,
                    "-c:v", "mpeg4", "-c:a", "mp3",
                    "-y", outputPath
                };
                
            case "mkv":
                return new String[]{
                    "ffmpeg", "-i", inputPath,
                    "-c:v", "libx264", "-c:a", "aac",
                    "-y", outputPath
                };
                
            case "webm":
                return new String[]{
                    "ffmpeg", "-i", inputPath,
                    "-c:v", "libvpx", "-c:a", "libvorbis",
                    "-y", outputPath
                };
                
            case "gif":
                return new String[]{
                    "ffmpeg", "-i", inputPath,
                    "-vf", "fps=10,scale=320:-1:flags=lanczos",
                    "-c:v", "gif",
                    "-y", outputPath
                };
                
            case "flv":
                return new String[]{
                    "ffmpeg", "-i", inputPath,
                    "-c:v", "flv", "-c:a", "mp3",
                    "-y", outputPath
                };
                
            case "3gp":
                return new String[]{
                    "ffmpeg", "-i", inputPath,
                    "-c:v", "h263", "-c:a", "libvo_aacenc",
                    "-ac", "1", "-b:v", "128k",
                    "-y", outputPath
                };
                
            case "mpg":
            case "mpeg":
                return new String[]{
                    "ffmpeg", "-i", inputPath,
                    "-c:v", "mpeg2video", "-c:a", "mp2",
                    "-y", outputPath
                };
                
            default:
                return null;
        }
    }
    
    // Inner class for progress monitoring
    private static class ProgressMonitor implements Runnable {
        private final Process process;
        private final String sessionId;
        
        public ProgressMonitor(Process process, String sessionId) {
            this.process = process;
            this.sessionId = sessionId;
        }
        
        @Override
        public void run() {
            try (BufferedReader reader = new BufferedReader(
                    new InputStreamReader(process.getInputStream()))) {
                
                String line;
                while ((line = reader.readLine()) != null) {
                    // Parse FFmpeg progress (look for time= or out_time_ms)
                    if (line.contains("time=") && !line.contains("N/A")) {
                        String timeStr = extractTimeFromLine(line);
                        if (timeStr != null) {
                            // Store progress in session (would need session access)
                            // For simplicity, we just log it
                            System.out.println("Conversion progress [" + sessionId + "]: " + timeStr);
                        }
                    }
                }
            } catch (Exception e) {
                // Ignore errors in progress monitoring
            }
        }
        
        private String extractTimeFromLine(String line) {
            int timeIndex = line.indexOf("time=");
            if (timeIndex != -1) {
                int endIndex = line.indexOf(" ", timeIndex);
                if (endIndex == -1) {
                    endIndex = line.length();
                }
                return line.substring(timeIndex + 5, endIndex).trim();
            }
            return null;
        }
    }
}