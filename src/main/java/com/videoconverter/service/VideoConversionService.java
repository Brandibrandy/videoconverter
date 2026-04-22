package com.videoconverter.service;

import java.io.BufferedReader;
import java.io.File;
import java.io.InputStreamReader;
import java.util.concurrent.TimeUnit;

public class VideoConversionService {
    
    private static final int CONVERSION_TIMEOUT_SECONDS = 30; // 30 seconds max
    
    public boolean convertVideo(String inputPath, String outputPath, String targetFormat, String sessionId) {
        
        File outputFile = new File(outputPath);
        File outputDir = outputFile.getParentFile();
        if (outputDir != null && !outputDir.exists()) {
            outputDir.mkdirs();
        }
        
        File inputFile = new File(inputPath);
        if (!inputFile.exists()) {
            return false;
        }
        
        String[] command = buildFFmpegCommand(inputPath, outputPath, targetFormat);
        
        if (command == null) {
            return false;
        }
        
        ProcessBuilder processBuilder = new ProcessBuilder(command);
        processBuilder.redirectErrorStream(true);
        
        try {
            Process process = processBuilder.start();
            
            // Read output to prevent buffer blocking
            try (BufferedReader reader = new BufferedReader(new InputStreamReader(process.getInputStream()))) {
                while (reader.readLine() != null) {
                    // Just consume output
                }
            }
            
            boolean finished = process.waitFor(CONVERSION_TIMEOUT_SECONDS, TimeUnit.SECONDS);
            int exitCode = process.exitValue();
            
            if (!finished) {
                process.destroyForcibly();
                return false;
            }
            
            return exitCode == 0 && outputFile.exists() && outputFile.length() > 0;
            
        } catch (Exception e) {
            return false;
        }
    }
    
    private String[] buildFFmpegCommand(String inputPath, String outputPath, String format) {
        
        String formatLower = format.toLowerCase();
        
        switch (formatLower) {
            case "mp4":
                // FASTEST possible settings for Render.com free tier
                return new String[]{
                    "ffmpeg", "-i", inputPath,
                    "-c:v", "libx264", "-preset", "ultrafast",
                    "-crf", "35",                    // Lower quality = faster
                    "-vf", "scale=480:-2,fps=15",    // Reduce to 480p, 15fps
                    "-c:a", "aac", "-b:a", "64k",    // Low audio bitrate
                    "-movflags", "+faststart",
                    "-y", outputPath
                };
                
            case "mov":
                return new String[]{
                    "ffmpeg", "-i", inputPath,
                    "-c:v", "libx264", "-preset", "ultrafast",
                    "-crf", "35",
                    "-vf", "scale=480:-2,fps=15",
                    "-c:a", "aac", "-b:a", "64k",
                    "-y", outputPath
                };
                
            case "avi":
                return new String[]{
                    "ffmpeg", "-i", inputPath,
                    "-c:v", "libx264", "-preset", "ultrafast",
                    "-crf", "35",
                    "-vf", "scale=480:-2,fps=15",
                    "-c:a", "aac", "-b:a", "64k",
                    "-y", outputPath
                };
                
            case "mkv":
                return new String[]{
                    "ffmpeg", "-i", inputPath,
                    "-c:v", "libx264", "-preset", "ultrafast",
                    "-crf", "35",
                    "-vf", "scale=480:-2,fps=15",
                    "-c:a", "aac", "-b:a", "64k",
                    "-y", outputPath
                };
                
            case "webm":
                return new String[]{
                    "ffmpeg", "-i", inputPath,
                    "-c:v", "libvpx", "-deadline", "realtime",
                    "-vf", "scale=480:-2,fps=15",
                    "-c:a", "libvorbis", "-b:a", "64k",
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
                    "-c:v", "flv", "-c:a", "mp3", "-b:a", "64k",
                    "-vf", "scale=480:-2,fps=15",
                    "-y", outputPath
                };
                
            case "3gp":
                return new String[]{
                    "ffmpeg", "-i", inputPath,
                    "-c:v", "h263", "-c:a", "aac",
                    "-ac", "1", "-b:v", "128k", "-b:a", "64k",
                    "-vf", "scale=320:240,fps=15",
                    "-y", outputPath
                };
                
            case "mpg":
            case "mpeg":
                return new String[]{
                    "ffmpeg", "-i", inputPath,
                    "-c:v", "mpeg2video", "-c:a", "mp2", "-b:a", "64k",
                    "-vf", "scale=480:-2,fps=15",
                    "-y", outputPath
                };
                
            default:
                return null;
        }
    }
}