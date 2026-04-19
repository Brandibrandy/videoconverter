package com.videoconverter.service;

import java.io.BufferedReader;
import java.io.File;
import java.io.InputStreamReader;
import java.util.concurrent.TimeUnit;

public class VideoConversionService {
    
    private static final int CONVERSION_TIMEOUT_SECONDS = 120; // 2 minutes (reduced from 5)
    
    public boolean convertVideo(String inputPath, String outputPath, String targetFormat, String sessionId) {
        
        System.out.println("=== VideoConversionService.convertVideo STARTED ===");
        System.out.println("Input: " + inputPath);
        System.out.println("Output: " + outputPath);
        System.out.println("Target format: " + targetFormat);
        
        // Build FFmpeg command based on target format
        String[] command = buildFFmpegCommand(inputPath, outputPath, targetFormat);
        
        if (command == null) {
            System.err.println("Failed to build FFmpeg command for format: " + targetFormat);
            return false;
        }
        
        // Print command for debugging
        System.out.println("FFmpeg command: " + String.join(" ", command));
        
        ProcessBuilder processBuilder = new ProcessBuilder(command);
        processBuilder.redirectErrorStream(true);
        
        try {
            Process process = processBuilder.start();
            
            // Read FFmpeg output for debugging
            StringBuilder ffmpegOutput = new StringBuilder();
            try (BufferedReader reader = new BufferedReader(new InputStreamReader(process.getInputStream()))) {
                String line;
                while ((line = reader.readLine()) != null) {
                    ffmpegOutput.append(line).append("\n");
                    // Log progress lines
                    if (line.contains("time=") || line.contains("frame=")) {
                        System.out.println("FFmpeg [" + sessionId + "]: " + line);
                    }
                }
            }
            
            boolean finished = process.waitFor(CONVERSION_TIMEOUT_SECONDS, TimeUnit.SECONDS);
            int exitCode = process.exitValue();
            
            System.out.println("FFmpeg exit code: " + exitCode);
            System.out.println("FFmpeg finished in time: " + finished);
            
            if (!finished) {
                process.destroyForcibly();
                System.err.println("FFmpeg timed out after " + CONVERSION_TIMEOUT_SECONDS + " seconds");
                return false;
            }
            
            // Check if output file exists and has content
            File outputFile = new File(outputPath);
            boolean fileExists = outputFile.exists();
            long fileSize = fileExists ? outputFile.length() : 0;
            
            System.out.println("Output file exists: " + fileExists);
            System.out.println("Output file size: " + fileSize + " bytes");
            
            boolean success = exitCode == 0 && fileExists && fileSize > 0;
            System.out.println("Conversion success: " + success);
            
            if (!success && exitCode != 0) {
                System.err.println("FFmpeg error output: " + ffmpegOutput.toString());
            }
            
            return success;
            
        } catch (Exception e) {
            System.err.println("FFmpeg exception: " + e.getMessage());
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
                    "-c:v", "libx264", "-c:a", "aac",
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
}