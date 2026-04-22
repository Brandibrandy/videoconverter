package com.videoconverter.service;

import java.io.BufferedReader;
import java.io.File;
import java.io.InputStreamReader;
import java.util.concurrent.TimeUnit;

public class VideoConversionService {
    
    private static final int CONVERSION_TIMEOUT_SECONDS = 20; // 20 seconds max
    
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
        
        // Add timeout to FFmpeg command
        String[] commandWithTimeout = new String[command.length + 2];
        commandWithTimeout[0] = "timeout";
        commandWithTimeout[1] = String.valueOf(CONVERSION_TIMEOUT_SECONDS);
        System.arraycopy(command, 0, commandWithTimeout, 2, command.length);
        
        ProcessBuilder processBuilder = new ProcessBuilder(commandWithTimeout);
        processBuilder.redirectErrorStream(true);
        
        try {
            Process process = processBuilder.start();
            
            // Read output
            try (BufferedReader reader = new BufferedReader(new InputStreamReader(process.getInputStream()))) {
                while (reader.readLine() != null) {
                    // consume output
                }
            }
            
            boolean finished = process.waitFor(CONVERSION_TIMEOUT_SECONDS + 5, TimeUnit.SECONDS);
            int exitCode = process.exitValue();
            
            if (!finished) {
                process.destroyForcibly();
                return false;
            }
            
            // timeout exit code 124 means timed out
            if (exitCode == 124) {
                return false;
            }
            
            return exitCode == 0 && outputFile.exists() && outputFile.length() > 0;
            
        } catch (Exception e) {
            return false;
        }
    }
    
    private String[] buildFFmpegCommand(String inputPath, String outputPath, String format) {
        
        String formatLower = format.toLowerCase();
        
        // EXTREME FAST SETTINGS - low quality but completes in <20 seconds
        switch (formatLower) {
            case "mp4":
                return new String[]{
                    "ffmpeg", "-i", inputPath,
                    "-c:v", "libx264", "-preset", "ultrafast",
                    "-crf", "45",
                    "-vf", "scale=240:-2,fps=8",
                    "-c:a", "aac", "-b:a", "24k",
                    "-movflags", "+faststart",
                    "-y", outputPath
                };
                
            case "mov":
                return new String[]{
                    "ffmpeg", "-i", inputPath,
                    "-c:v", "libx264", "-preset", "ultrafast",
                    "-crf", "45",
                    "-vf", "scale=240:-2,fps=8",
                    "-c:a", "aac", "-b:a", "24k",
                    "-y", outputPath
                };
                
            case "avi":
                return new String[]{
                    "ffmpeg", "-i", inputPath,
                    "-c:v", "libx264", "-preset", "ultrafast",
                    "-crf", "45",
                    "-vf", "scale=240:-2,fps=8",
                    "-c:a", "aac", "-b:a", "24k",
                    "-y", outputPath
                };
                
            case "mkv":
                return new String[]{
                    "ffmpeg", "-i", inputPath,
                    "-c:v", "libx264", "-preset", "ultrafast",
                    "-crf", "45",
                    "-vf", "scale=240:-2,fps=8",
                    "-c:a", "aac", "-b:a", "24k",
                    "-max_muxing_queue_size", "1024",
                    "-y", outputPath
                };
                
            case "webm":
                return new String[]{
                    "ffmpeg", "-i", inputPath,
                    "-c:v", "libvpx", "-deadline", "realtime",
                    "-crf", "63",
                    "-vf", "scale=240:-2,fps=6",
                    "-c:a", "libvorbis", "-b:a", "24k",
                    "-y", outputPath
                };
                
            case "gif":
                return new String[]{
                    "ffmpeg", "-i", inputPath,
                    "-vf", "fps=5,scale=240:-1:flags=lanczos",
                    "-c:v", "gif",
                    "-y", outputPath
                };
                
            case "flv":
                return new String[]{
                    "ffmpeg", "-i", inputPath,
                    "-c:v", "flv", "-c:a", "mp3", "-b:a", "24k",
                    "-vf", "scale=240:-2,fps=8",
                    "-y", outputPath
                };
                
            case "3gp":
                return new String[]{
                    "ffmpeg", "-i", inputPath,
                    "-c:v", "h263", "-c:a", "aac",
                    "-ac", "1", "-b:v", "64k", "-b:a", "24k",
                    "-vf", "scale=176:144,fps=8",
                    "-y", outputPath
                };
                
            default:
                return null;
        }
    }
}