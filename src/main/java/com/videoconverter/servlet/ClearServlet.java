package com.videoconverter.servlet;

import com.videoconverter.util.FileUtil;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;

@WebServlet("/clear")
public class ClearServlet extends HttpServlet {
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        // DO NOT KILL FFMPEG PROCESSES - let them finish naturally
        // Killing them causes more problems
        
        HttpSession oldSession = request.getSession(false);
        
        if (oldSession != null) {
            String sessionId = oldSession.getId();
            
            // Clean up old files but don't kill running processes
            FileUtil.cleanupSessionFiles(sessionId);
            
            // Clear ALL session attributes
            try {
                oldSession.removeAttribute("inputFile");
                oldSession.removeAttribute("outputFile");
                oldSession.removeAttribute("convertedFile");
                oldSession.removeAttribute("inputFileName");
                oldSession.removeAttribute("originalFormat");
                oldSession.removeAttribute("targetFormat");
                oldSession.removeAttribute("conversionStatus");
                oldSession.removeAttribute("conversionProgress");
                oldSession.removeAttribute("convertedFileName");
                oldSession.removeAttribute("convertedFileSize");
                oldSession.removeAttribute("uploadSuccess");
                oldSession.removeAttribute("conversionComplete");
                oldSession.removeAttribute("conversionSuccess");
                oldSession.removeAttribute("conversionError");
                oldSession.removeAttribute("uniqueId");
                oldSession.removeAttribute("metadata");
                oldSession.removeAttribute("fileSize");
                
                // IMPORTANT: Don't invalidate the session while FFmpeg is running!
                // Just clear attributes, keep session alive
                
            } catch (IllegalStateException e) {
                System.out.println("Session already invalidated: " + sessionId);
            }
            
            System.out.println("Session attributes cleared for: " + sessionId);
        }
        
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        response.getWriter().print("{\"success\": true, \"message\": \"Session cleared\"}");
        response.getWriter().flush();
    }
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        doPost(request, response);
    }
}