package com.videoconverter.service;

import java.io.File;
import java.io.FileInputStream;
import java.io.IOException;
import java.util.HashMap;
import java.util.Map;

public class FormatDetectorService {
    
    // Magic bytes for different file formats
    private static final Map<String, byte[]> MAGIC_BYTES = new HashMap<>();
    
    static {
        MAGIC_BYTES.put("mp4", new byte[]{0x66, 0x74, 0x79, 0x70}); // ftyp
        MAGIC_BYTES.put("mov", new byte[]{0x66, 0x74, 0x79, 0x70}); // ftyp
        MAGIC_BYTES.put("avi", new byte[]{0x52, 0x49, 0x46, 0x46}); // RIFF
        MAGIC_BYTES.put("mkv", new byte[]{(byte)0x1A, (byte)0x45, (byte)0xDF, (byte)0xA3}); // EBML header
        MAGIC_BYTES.put("webm", new byte[]{(byte)0x1A, (byte)0x45, (byte)0xDF, (byte)0xA3}); // EBML header
        MAGIC_BYTES.put("flv", new byte[]{0x46, 0x4C, 0x56, 0x01}); // FLV
        MAGIC_BYTES.put("3gp", new byte[]{0x66, 0x74, 0x79, 0x70}); // ftyp
    }
    
    public static String detectFormat(File file) throws IOException {
        byte[] header = new byte[8];
        
        try (FileInputStream fis = new FileInputStream(file)) {
            int bytesRead = fis.read(header);
            if (bytesRead < 4) {
                return null;
            }
        }
        
        // Check MP4/MOV/3GP (ftyp box)
        if (header[4] == 0x66 && header[5] == 0x74 && header[6] == 0x79 && header[7] == 0x70) {
            // Read brand after ftyp
            byte[] brand = new byte[4];
            try (FileInputStream fis = new FileInputStream(file)) {
                fis.skip(8);
                fis.read(brand);
                String brandStr = new String(brand);
                if (brandStr.contains("mp4") || brandStr.contains("isom")) {
                    return "mp4";
                } else if (brandStr.contains("qt")) {
                    return "mov";
                } else if (brandStr.contains("3gp")) {
                    return "3gp";
                }
            } catch (Exception e) {
                // Ignore
            }
            return "mp4"; // Default to mp4
        }
        
        // Check AVI
        if (header[0] == 0x52 && header[1] == 0x49 && header[2] == 0x46 && header[3] == 0x46) {
            return "avi";
        }
        
        // Check MKV/WEBM (EBML)
        if (header[0] == (byte)0x1A && header[1] == (byte)0x45 && header[2] == (byte)0xDF && header[3] == (byte)0xA3) {
            // Check for webm doc type
            try (FileInputStream fis = new FileInputStream(file)) {
                fis.skip(0x42);
                byte[] docType = new byte[4];
                fis.read(docType);
                String docTypeStr = new String(docType);
                if (docTypeStr.contains("webm")) {
                    return "webm";
                }
            } catch (Exception e) {
                // Ignore
            }
            return "mkv";
        }
        
        // Check FLV
        if (header[0] == 0x46 && header[1] == 0x4C && header[2] == 0x56 && header[3] == 0x01) {
            return "flv";
        }
        
        return null;
    }
    
    public static boolean isValidVideoFile(File file) throws IOException {
        String format = detectFormat(file);
        return format != null;
    }
}