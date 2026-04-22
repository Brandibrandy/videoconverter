package com.videoconverter.service;

import java.io.BufferedReader;
import java.io.File;
import java.io.InputStreamReader;
import java.util.concurrent.TimeUnit;

public class VideoConversionService {
    
    private static final int CONVERSION_TIMEOUT_SECONDS = 25;
    
    public boolean convertVideo(String inputPath, String outputPath, String targetFormat, String sessionId) {
        
        System.out.println("=== convertVideo STARTED for session: " + sessionId);
        System.out.println("Input: " + inputPath);
        System.out.println("Output: " + outputPath);
        System.out.println("Target format: " + targetFormat);
        
        File outputFile = new File(outputPath);
        File outputDir = outputFile.getParentFile();
        if (outputDir != null && !outputDir.exists()) {
            outputDir.mkdirs();
        }
        
        File inputFile = new File(inputPath);
        if (!inputFile.exists()) {
            System.err.println("Input file does not exist: " + inputPath);
            return false;
        }
        
        System.out.println("Input file size: " + inputFile.length() + " bytes");
        
        String[] command = buildFFmpegCommand(inputPath, outputPath, targetFormat);
        
        if (command == null) {
            System.err.println("No command built for format: " + targetFormat);
            return false;
        }
        
        System.out.println("FFmpeg command: " + String.join(" ", command));
        
        ProcessBuilder processBuilder = new ProcessBuilder(command);
        processBuilder.redirectErrorStream(true);
        
        try {
            Process process = processBuilder.start();
            
            StringBuilder ffmpegOutput = new StringBuilder();
            try (BufferedReader reader = new BufferedReader(new InputStreamReader(process.getInputStream()))) {
                String line;
                while ((line = reader.readLine()) != null) {
                    ffmpegOutput.append(line).append("\n");
                    System.out.println("FFmpeg [" + sessionId + "]: " + line);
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
        
        // Common buffer size fix for all formats
        switch (formatLower) {
            case "mp4":
                return new String[]{
                    "ffmpeg", "-i", inputPath,
                    "-c:v", "libx264", "-preset", "ultrafast",
                    "-crf", "40",
                    "-vf", "scale=320:-2,fps=10",
                    "-c:a", "aac", "-b:a", "32k",
                    "-movflags", "+faststart",
                    "-max_muxing_queue_size", "1024",
                    "-y", outputPath
                };
                
            case "mov":
                return new String[]{
                    "ffmpeg", "-i", inputPath,
                    "-c:v", "libx264", "-preset", "ultrafast",
                    "-crf", "40",
                    "-vf", "scale=320:-2,fps=10",
                    "-c:a", "aac", "-b:a", "32k",
                    "-max_muxing_queue_size", "1024",
                    "-y", outputPath
                };
                
            case "avi":
                return new String[]{
                    "ffmpeg", "-i", inputPath,
                    "-c:v", "libx264", "-preset", "ultrafast",
                    "-crf", "40",
                    "-vf", "scale=320:-2,fps=10",
                    "-c:a", "aac", "-b:a", "32k",
                    "-max_muxing_queue_size", "1024",
                    "-y", outputPath
                };
                
            case "mkv":
                return new String[]{
                    "ffmpeg", "-i", inputPath,
                    "-c:v", "libx264", "-preset", "ultrafast",
                    "-crf", "40",
                    "-vf", "scale=320:-2,fps=10",
                    "-c:a", "aac", "-b:a", "32k",
                    "-max_muxing_queue_size", "1024",
                    "-y", outputPath
                };
                
            case "webm":
                return new String[]{
                    "ffmpeg", "-i", inputPath,
                    "-c:v", "libvpx", "-deadline", "realtime",
                    "-crf", "50",
                    "-vf", "scale=320:-2,fps=8",
                    "-c:a", "libopus", "-b:a", "32k",
                    "-max_muxing_queue_size", "1024",
                    "-y", outputPath
                };
                
            case "gif":
                return new String[]{
                    "ffmpeg", "-i", inputPath,
                    "-vf", "fps=6,scale=320:-1:flags=lanczos",
                    "-c:v", "gif",
                    "-max_muxing_queue_size", "1024",
                    "-y", outputPath
                };
                
            case "flv":
                return new String[]{
                    "ffmpeg", "-i", inputPath,
                    "-c:v", "flv", "-c:a", "mp3", "-b:a", "32k",
                    "-vf", "scale=320:-2,fps=10",
                    "-max_muxing_queue_size", "1024",
                    "-y", outputPath
                };
                
            case "3gp":
                return new String[]{
                    "ffmpeg", "-i", inputPath,
                    "-c:v", "h263", "-c:a", "aac",
                    "-ac", "1", "-b:v", "64k", "-b:a", "32k",
                    "-vf", "scale=176:144,fps=10",
                    "-max_muxing_queue_size", "1024",
                    "-y", outputPath
                };
                
            case "mpg":
            case "mpeg":
                return new String[]{
                    "ffmpeg", "-i", inputPath,
                    "-c:v", "mpeg2video", "-c:a", "mp2", "-b:a", "32k",
                    "-vf", "scale=320:-2,fps=10",
                    "-max_muxing_queue_size", "1024",
                    "-y", outputPath
                };
                
            default:
                return null;
        }
    }
}