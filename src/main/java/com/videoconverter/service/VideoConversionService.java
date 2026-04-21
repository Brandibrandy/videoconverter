package com.videoconverter.service;

import java.io.BufferedReader;
import java.io.File;
import java.io.InputStreamReader;
import java.util.concurrent.TimeUnit;

public class VideoConversionService {
    
    private static final int CONVERSION_TIMEOUT_SECONDS = 600; // 10 minutes for larger files
    
    public boolean convertVideo(String inputPath, String outputPath, String targetFormat, String sessionId) {
        
        System.out.println("=== VideoConversionService.convertVideo STARTED ===");
        System.out.println("Input: " + inputPath);
        System.out.println("Output: " + outputPath);
        System.out.println("Target format: " + targetFormat);
        
        // CRITICAL: Ensure output directory exists
        File outputFile = new File(outputPath);
        File outputDir = outputFile.getParentFile();
        if (outputDir != null && !outputDir.exists()) {
            boolean created = outputDir.mkdirs();
            System.out.println("Created output directory: " + outputDir.getAbsolutePath() + " - Success: " + created);
        }
        
        // Check if input file exists
        File inputFile = new File(inputPath);
        if (!inputFile.exists()) {
            System.err.println("Input file does not exist: " + inputPath);
            return false;
        }
        
        System.out.println("Input file size: " + inputFile.length() + " bytes");
        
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
                    if (line.contains("time=") || line.contains("frame=") || line.contains("error") || line.contains("Error")) {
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
                System.err.println("FFmpeg output: " + ffmpegOutput.toString());
                return false;
            }
            
            // Check if output file exists and has content
            boolean fileExists = outputFile.exists();
            long fileSize = fileExists ? outputFile.length() : 0;
            
            System.out.println("Output file exists: " + fileExists);
            System.out.println("Output file path: " + outputPath);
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
                // Using ultrafast preset for speed
                return new String[]{
                    "ffmpeg", "-i", inputPath,
                    "-c:v", "libx264", "-preset", "ultrafast",
                    "-c:a", "aac", "-b:a", "96k",
                    "-movflags", "+faststart",
                    "-y", outputPath
                };
                
            case "mov":
                return new String[]{
                    "ffmpeg", "-i", inputPath,
                    "-c:v", "libx264", "-preset", "ultrafast",
                    "-c:a", "aac", "-b:a", "96k",
                    "-y", outputPath
                };
                
            case "avi":
                return new String[]{
                    "ffmpeg", "-i", inputPath,
                    "-c:v", "libx264", "-preset", "ultrafast",
                    "-c:a", "aac", "-b:a", "96k",
                    "-y", outputPath
                };
                
            case "mkv":
                return new String[]{
                    "ffmpeg", "-i", inputPath,
                    "-c:v", "libx264", "-preset", "ultrafast",
                    "-c:a", "aac", "-b:a", "96k",
                    "-y", outputPath
                };
                
            case "webm":
                return new String[]{
                    "ffmpeg", "-i", inputPath,
                    "-c:v", "libvpx", "-deadline", "realtime",
                    "-c:a", "libvorbis", "-b:a", "96k",
                    "-y", outputPath
                };
                
            case "gif":
                return new String[]{
                    "ffmpeg", "-i", inputPath,
                    "-vf", "fps=8,scale=320:-1:flags=lanczos",
                    "-c:v", "gif",
                    "-y", outputPath
                };
                
            case "flv":
                return new String[]{
                    "ffmpeg", "-i", inputPath,
                    "-c:v", "flv", "-c:a", "mp3", "-b:a", "96k",
                    "-y", outputPath
                };
                
            case "3gp":
                // FIXED: Use 'aac' encoder instead of 'libvo_aacenc' (not available)
                return new String[]{
                    "ffmpeg", "-i", inputPath,
                    "-c:v", "h263", "-c:a", "aac",
                    "-ac", "1", "-b:v", "128k", "-b:a", "64k",
                    "-y", outputPath
                };
                
            case "mpg":
            case "mpeg":
                return new String[]{
                    "ffmpeg", "-i", inputPath,
                    "-c:v", "mpeg2video", "-c:a", "mp2", "-b:a", "96k",
                    "-y", outputPath
                };
                
            default:
                return null;
        }
    }
}