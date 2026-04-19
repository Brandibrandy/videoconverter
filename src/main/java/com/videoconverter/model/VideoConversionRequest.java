package com.videoconverter.model;

import java.io.File;
import java.util.Date;

public class VideoConversionRequest {
    private String id;
    private String sessionId;
    private File inputFile;
    private File outputFile;
    private String inputFormat;
    private String targetFormat;
    private String originalFileName;
    private long fileSize;
    private Date uploadTime;
    private Date conversionStartTime;
    private Date conversionEndTime;
    private String status; // PENDING, PROCESSING, COMPLETED, FAILED
    private int progress;
    private String errorMessage;
    
    public VideoConversionRequest() {
        this.id = java.util.UUID.randomUUID().toString();
        this.uploadTime = new Date();
        this.status = "PENDING";
        this.progress = 0;
    }
    
    // Getters and Setters
    public String getId() { return id; }
    public void setId(String id) { this.id = id; }
    
    public String getSessionId() { return sessionId; }
    public void setSessionId(String sessionId) { this.sessionId = sessionId; }
    
    public File getInputFile() { return inputFile; }
    public void setInputFile(File inputFile) { this.inputFile = inputFile; }
    
    public File getOutputFile() { return outputFile; }
    public void setOutputFile(File outputFile) { this.outputFile = outputFile; }
    
    public String getInputFormat() { return inputFormat; }
    public void setInputFormat(String inputFormat) { this.inputFormat = inputFormat; }
    
    public String getTargetFormat() { return targetFormat; }
    public void setTargetFormat(String targetFormat) { this.targetFormat = targetFormat; }
    
    public String getOriginalFileName() { return originalFileName; }
    public void setOriginalFileName(String originalFileName) { this.originalFileName = originalFileName; }
    
    public long getFileSize() { return fileSize; }
    public void setFileSize(long fileSize) { this.fileSize = fileSize; }
    
    public Date getUploadTime() { return uploadTime; }
    public void setUploadTime(Date uploadTime) { this.uploadTime = uploadTime; }
    
    public Date getConversionStartTime() { return conversionStartTime; }
    public void setConversionStartTime(Date conversionStartTime) { this.conversionStartTime = conversionStartTime; }
    
    public Date getConversionEndTime() { return conversionEndTime; }
    public void setConversionEndTime(Date conversionEndTime) { this.conversionEndTime = conversionEndTime; }
    
    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }
    
    public int getProgress() { return progress; }
    public void setProgress(int progress) { this.progress = progress; }
    
    public String getErrorMessage() { return errorMessage; }
    public void setErrorMessage(String errorMessage) { this.errorMessage = errorMessage; }
    
    public long getConversionDuration() {
        if (conversionStartTime != null && conversionEndTime != null) {
            return conversionEndTime.getTime() - conversionStartTime.getTime();
        }
        return 0;
    }
}