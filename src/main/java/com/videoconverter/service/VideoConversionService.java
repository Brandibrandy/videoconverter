package com.videoconverter.service;

import java.io.BufferedReader;
import java.io.File;
import java.io.IOException;
import java.io.InputStreamReader;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.List;

public class VideoConversionService {

    public interface ProgressListener {
        void onProgress(long processedTimeMicros, double durationSeconds);
    }

    public boolean convertVideo(String inputPath, String outputPath, String targetFormat, String sessionId,
            double durationSeconds, ProgressListener progressListener) {
        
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
        
        String[] conversionCommand = buildFFmpegCommand(inputPath, outputPath, targetFormat);
        
        if (conversionCommand == null) {
            System.err.println("No command built for format: " + targetFormat);
            return false;
        }

        List<String> command = new ArrayList<>();
        command.add(conversionCommand[0]);
        command.add("-nostdin");
        command.add("-progress");
        command.add("pipe:1");
        command.add("-nostats");
        for (int i = 1; i < conversionCommand.length; i++) {
            command.add(conversionCommand[i]);
        }

        ProcessBuilder processBuilder = new ProcessBuilder(command);
        Process process = null;

        try {
            process = processBuilder.start();

            final Process conversionProcess = process;
            StringBuilder ffmpegError = new StringBuilder();
            Thread errorReader = new Thread(() -> {
                try (BufferedReader reader = new BufferedReader(new InputStreamReader(
                        conversionProcess.getErrorStream(), StandardCharsets.UTF_8))) {
                    String line;
                    while ((line = reader.readLine()) != null) {
                        ffmpegError.append(line).append(System.lineSeparator());
                        System.out.println("FFmpeg [" + sessionId + "]: " + line);
                    }
                } catch (IOException e) {
                    System.err.println("Could not read FFmpeg errors for session " + sessionId + ": " + e.getMessage());
                }
            }, "ffmpeg-error-" + sessionId);
            errorReader.setDaemon(true);
            errorReader.start();

            long lastProgressTimeMicros = -1;
            try (BufferedReader progressReader = new BufferedReader(new InputStreamReader(
                    process.getInputStream(), StandardCharsets.UTF_8))) {
                String line;
                while ((line = progressReader.readLine()) != null) {
                    long processedTimeMicros = parseProgressTimeMicros(line);
                    if (processedTimeMicros >= 0 && processedTimeMicros > lastProgressTimeMicros) {
                        lastProgressTimeMicros = processedTimeMicros;
                        if (progressListener != null) {
                            progressListener.onProgress(processedTimeMicros, durationSeconds);
                        }
                    }
                }
            }

            int exitCode = process.waitFor();
            errorReader.join();
            System.out.println("FFmpeg exit code: " + exitCode);

            boolean fileExists = outputFile.exists();
            long fileSize = fileExists ? outputFile.length() : 0;
            
            System.out.println("Output file exists: " + fileExists);
            System.out.println("Output file path: " + outputPath);
            System.out.println("Output file size: " + fileSize + " bytes");
            
            boolean success = exitCode == 0 && fileExists && fileSize > 0;
            System.out.println("Conversion success: " + success);
            
            if (!success && exitCode != 0) {
                System.err.println("FFmpeg error output: " + ffmpegError);
            }
            if (!success && outputFile.exists() && !outputFile.delete()) {
                System.err.println("Could not remove incomplete FFmpeg output: " + outputPath);
            }
            
            return success;
            
        } catch (IOException e) {
            if (process != null && process.isAlive()) {
                process.destroyForcibly();
            }
            System.err.println("FFmpeg exception: " + e.getMessage());
            deleteIncompleteOutput(outputFile, outputPath);
            return false;
        } catch (InterruptedException e) {
            if (process != null && process.isAlive()) {
                process.destroyForcibly();
            }
            Thread.currentThread().interrupt();
            System.err.println("FFmpeg conversion interrupted for session " + sessionId);
            deleteIncompleteOutput(outputFile, outputPath);
            return false;
        }
    }

    private long parseProgressTimeMicros(String line) {
        String value;
        if (line.startsWith("out_time_us=")) {
            value = line.substring("out_time_us=".length());
        } else if (line.startsWith("out_time_ms=")) {
            value = line.substring("out_time_ms=".length());
        } else if (line.startsWith("out_time=")) {
            String[] parts = line.substring("out_time=".length()).split(":");
            if (parts.length != 3) return -1;
            try {
                double seconds = Long.parseLong(parts[0]) * 3600d
                    + Long.parseLong(parts[1]) * 60d
                    + Double.parseDouble(parts[2]);
                return seconds >= 0 ? (long) (seconds * 1_000_000) : -1;
            } catch (NumberFormatException e) {
                return -1;
            }
        } else {
            return -1;
        }

        try {
            return Long.parseLong(value);
        } catch (NumberFormatException e) {
            return -1;
        }
    }

    private void deleteIncompleteOutput(File outputFile, String outputPath) {
        if (outputFile.exists() && !outputFile.delete()) {
            System.err.println("Could not remove incomplete FFmpeg output: " + outputPath);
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