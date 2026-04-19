package com.videoconverter.util;

import java.io.BufferedReader;
import java.io.InputStreamReader;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.List;

public class FFmpegUtil {
    
    private static final List<String> SUPPORTED_INPUT_FORMATS = Arrays.asList(
        "mp4", "mov", "avi", "mkv", "webm", "flv", "3gp", "mpg", "mpeg", "m4v"
    );
    
    private static final List<String> SUPPORTED_OUTPUT_FORMATS = Arrays.asList(
        "mp4", "mov", "avi", "mkv", "webm", "gif", "flv", "3gp", "mpg", "mpeg"
    );
    
    public static boolean isSupportedInputFormat(String format) {
        return SUPPORTED_INPUT_FORMATS.contains(format.toLowerCase());
    }
    
    public static boolean isSupportedOutputFormat(String format) {
        return SUPPORTED_OUTPUT_FORMATS.contains(format.toLowerCase());
    }
    
    public static List<String> getSupportedInputFormats() {
        return new ArrayList<>(SUPPORTED_INPUT_FORMATS);
    }
    
    public static List<String> getSupportedOutputFormats() {
        return new ArrayList<>(SUPPORTED_OUTPUT_FORMATS);
    }
    
    public static String getVideoMetadata(String videoPath) throws Exception {
        List<String> command = Arrays.asList(
            "ffprobe", "-v", "quiet", "-print_format", "json",
            "-show_format", "-show_streams", videoPath
        );
        
        ProcessBuilder pb = new ProcessBuilder(command);
        pb.redirectErrorStream(true);
        Process process = pb.start();
        
        StringBuilder output = new StringBuilder();
        try (BufferedReader reader = new BufferedReader(new InputStreamReader(process.getInputStream()))) {
            String line;
            while ((line = reader.readLine()) != null) {
                output.append(line);
            }
        }
        
        int exitCode = process.waitFor();
        if (exitCode == 0) {
            return output.toString();
        } else {
            throw new Exception("Failed to get video metadata");
        }
    }
    
    public static boolean validateFFmpegInstallation() {
        try {
            Process process = Runtime.getRuntime().exec(new String[]{"ffmpeg", "-version"});
            int exitCode = process.waitFor();
            return exitCode == 0;
        } catch (Exception e) {
            return false;
        }
    }
    
    public static String getFFmpegVersion() {
        try {
            Process process = Runtime.getRuntime().exec(new String[]{"ffmpeg", "-version"});
            try (BufferedReader reader = new BufferedReader(new InputStreamReader(process.getInputStream()))) {
                String firstLine = reader.readLine();
                if (firstLine != null && firstLine.contains("ffmpeg version")) {
                    return firstLine.split("version")[1].trim().split(" ")[0];
                }
            }
            process.waitFor();
        } catch (Exception e) {
            return "Unknown";
        }
        return "Unknown";
    }
}