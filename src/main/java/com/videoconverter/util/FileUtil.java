package com.videoconverter.util;

import java.io.File;
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.nio.file.attribute.BasicFileAttributes;
import java.util.Comparator;
import java.util.HashMap;
import java.util.Map;
import java.util.stream.Stream;

public class FileUtil {
    
    private static final String BASE_TEMP_DIR = System.getProperty("java.io.tmpdir") + "/video-converter";
    private static final long MAX_FILE_AGE_HOURS = 1; // Delete files older than 1 hour
    
    static {
        // Create base directories
        new File(BASE_TEMP_DIR).mkdirs();
    }
    
    public static File getUploadDirectory(String sessionId) {
        File dir = new File(BASE_TEMP_DIR + "/" + sessionId + "/uploads");
        dir.mkdirs();
        return dir;
    }
    
    public static File getConvertedDirectory(String sessionId) {
        File dir = new File(BASE_TEMP_DIR + "/" + sessionId + "/converted");
        dir.mkdirs();
        return dir;
    }
    
    public static File getTempDirectory() {
        File dir = new File(BASE_TEMP_DIR + "/temp");
        dir.mkdirs();
        return dir;
    }
    
    public static String getFileExtension(String fileName) {
        int lastDot = fileName.lastIndexOf(".");
        if (lastDot > 0) {
            return fileName.substring(lastDot + 1);
        }
        return "";
    }
    
    public static String getBaseName(String fileName) {
        int lastDot = fileName.lastIndexOf(".");
        if (lastDot > 0) {
            return fileName.substring(0, lastDot);
        }
        return fileName;
    }
    
    public static String getMimeType(String format) {
        Map<String, String> mimeTypes = new HashMap<>();
        mimeTypes.put("mp4", "video/mp4");
        mimeTypes.put("mov", "video/quicktime");
        mimeTypes.put("avi", "video/x-msvideo");
        mimeTypes.put("mkv", "video/x-matroska");
        mimeTypes.put("webm", "video/webm");
        mimeTypes.put("gif", "image/gif");
        mimeTypes.put("flv", "video/x-flv");
        mimeTypes.put("3gp", "video/3gpp");
        mimeTypes.put("mpg", "video/mpeg");
        mimeTypes.put("mpeg", "video/mpeg");
        
        return mimeTypes.getOrDefault(format.toLowerCase(), "application/octet-stream");
    }
    
    public static void cleanupSessionFiles(String sessionId) {
        File sessionDir = new File(BASE_TEMP_DIR + "/" + sessionId);
        if (sessionDir.exists()) {
            deleteDirectory(sessionDir);
        }
    }
    
    public static void cleanupOldFiles(String currentSessionId) {
        try {
            Path tempPath = Paths.get(BASE_TEMP_DIR);
            if (!Files.exists(tempPath)) {
                return;
            }
            
            long cutoffTime = System.currentTimeMillis() - (MAX_FILE_AGE_HOURS * 60 * 60 * 1000);
            
            try (Stream<Path> paths = Files.walk(tempPath)) {
                paths.filter(Files::isRegularFile)
                     .forEach(path -> {
                         try {
                             BasicFileAttributes attrs = Files.readAttributes(path, BasicFileAttributes.class);
                             if (attrs.creationTime().toMillis() < cutoffTime) {
                                 // Don't delete current session files
                                 if (!path.toString().contains(currentSessionId)) {
                                     Files.deleteIfExists(path);
                                 }
                             }
                         } catch (IOException e) {
                             // Ignore deletion errors
                         }
                     });
            }
            
            // Delete empty directories
            try (Stream<Path> paths = Files.walk(tempPath)) {
                paths.filter(Files::isDirectory)
                     .sorted(Comparator.reverseOrder())
                     .forEach(path -> {
                         try {
                             if (!path.equals(tempPath)) {
                                 Files.deleteIfExists(path);
                             }
                         } catch (IOException e) {
                             // Ignore
                         }
                     });
            }
            
        } catch (IOException e) {
            e.printStackTrace();
        }
    }
    
    private static void deleteDirectory(File directory) {
        File[] files = directory.listFiles();
        if (files != null) {
            for (File file : files) {
                if (file.isDirectory()) {
                    deleteDirectory(file);
                } else {
                    file.delete();
                }
            }
        }
        directory.delete();
    }
    
    public static long getFileSizeInMB(long bytes) {
        return bytes / (1024 * 1024);
    }
    
    public static String formatFileSize(long bytes) {
        if (bytes < 1024) {
            return bytes + " B";
        } else if (bytes < 1024 * 1024) {
            return String.format("%.2f KB", bytes / 1024.0);
        } else if (bytes < 1024 * 1024 * 1024) {
            return String.format("%.2f MB", bytes / (1024.0 * 1024));
        } else {
            return String.format("%.2f GB", bytes / (1024.0 * 1024 * 1024));
        }
    }
}