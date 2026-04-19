package com.videoconverter.servlet;

import com.videoconverter.service.VideoConversionService;
import com.videoconverter.util.FFmpegUtil;
import com.videoconverter.util.FileUtil;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.File;
import java.io.IOException;
import java.io.PrintWriter;

@WebServlet("/convert")
public class ConvertServlet extends HttpServlet {
    
    private VideoConversionService conversionService;
    
    @Override
    public void init() throws ServletException {
        super.init();
        conversionService = new VideoConversionService();
    }
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        HttpSession session = request.getSession();
        
        // Get file paths from session
        File inputFile = (File) session.getAttribute("inputFile");
        File outputFile = (File) session.getAttribute("outputFile");
        String targetFormat = (String) session.getAttribute("targetFormat");
        String originalFormat = (String) session.getAttribute("originalFormat");
        
        if (inputFile == null || !inputFile.exists()) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Input file not found");
            return;
        }
        
        if (targetFormat == null) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Target format not specified");
            return;
        }
        
        // Check if conversion is needed
        if (originalFormat.equalsIgnoreCase(targetFormat)) {
            session.setAttribute("conversionNeeded", false);
            session.setAttribute("convertedFile", inputFile);
            session.setAttribute("convertedFileName", 
                FileUtil.getBaseName((String) session.getAttribute("inputFileName")) + "." + targetFormat);
            response.sendRedirect(request.getContextPath() + "/download.jsp");
            return;
        }
        
        // Perform conversion
        try {
            session.setAttribute("conversionStatus", "processing");
            session.setAttribute("conversionProgress", 0);
            
            boolean success = conversionService.convertVideo(
                inputFile.getAbsolutePath(),
                outputFile.getAbsolutePath(),
                targetFormat,
                session.getId()
            );
            
            if (success && outputFile.exists() && outputFile.length() > 0) {
                session.setAttribute("conversionStatus", "completed");
                session.setAttribute("conversionProgress", 100);
                session.setAttribute("convertedFile", outputFile);
                session.setAttribute("convertedFileName", outputFile.getName());
                session.setAttribute("convertedFileSize", outputFile.length());
                
                response.sendRedirect(request.getContextPath() + "/download.jsp");
            } else {
                throw new Exception("Conversion failed - output file is empty or missing");
            }
            
        } catch (Exception e) {
            e.printStackTrace();
            session.setAttribute("conversionStatus", "failed");
            session.setAttribute("conversionError", e.getMessage());
            response.sendRedirect(request.getContextPath() + "/error.jsp");
        }
    }
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        HttpSession session = request.getSession();
        Integer progress = (Integer) session.getAttribute("conversionProgress");
        String status = (String) session.getAttribute("conversionStatus");
        
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        PrintWriter out = response.getWriter();
        
        if (progress != null) {
            out.print("{\"progress\": " + progress + ", \"status\": \"" + (status != null ? status : "processing") + "\"}");
        } else {
            out.print("{\"progress\": 0, \"status\": \"pending\"}");
        }
        out.flush();
    }
}