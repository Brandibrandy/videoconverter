package com.videoconverter.servlet;

import com.videoconverter.util.FFmpegUtil;
import com.videoconverter.util.JsonUtil;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.io.PrintWriter;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@WebServlet("/formats")
public class FormatServlet extends HttpServlet {
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        
        Map<String, Object> formatsMap = new HashMap<>();
        formatsMap.put("inputFormats", FFmpegUtil.getSupportedInputFormats());
        formatsMap.put("outputFormats", FFmpegUtil.getSupportedOutputFormats());
        
        // Add format descriptions
        Map<String, String> formatDescriptions = new HashMap<>();
        formatDescriptions.put("mp4", "MPEG-4 - Best compatibility");
        formatDescriptions.put("mov", "QuickTime - Apple format");
        formatDescriptions.put("avi", "Audio Video Interleave - Legacy");
        formatDescriptions.put("mkv", "Matroska - High quality");
        formatDescriptions.put("webm", "WebM - Web optimized");
        formatDescriptions.put("gif", "GIF - Animated image");
        formatDescriptions.put("flv", "Flash Video - Legacy");
        formatDescriptions.put("3gp", "3GPP - Mobile");
        formatDescriptions.put("mpg", "MPEG - Legacy");
        formatDescriptions.put("mpeg", "MPEG - Legacy");
        
        formatsMap.put("descriptions", formatDescriptions);
        
        String jsonResponse = JsonUtil.toJson(formatsMap);
        
        PrintWriter out = response.getWriter();
        out.print(jsonResponse);
        out.flush();
    }
}