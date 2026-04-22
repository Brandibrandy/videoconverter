package com.videoconverter.servlet;

import com.videoconverter.util.FileUtil;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.BufferedReader;
import java.io.IOException;
import java.io.InputStreamReader;

@WebServlet("/clear")
public class ClearServlet extends HttpServlet {
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        // Kill ALL running FFmpeg processes
        try {
            ProcessBuilder findProcess = new ProcessBuilder("sh", "-c", "pkill -9 ffmpeg");
            Process killProcess = findProcess.start();
            killProcess.waitFor();
            System.out.println("Killed all FFmpeg processes");
        } catch (Exception e) {
            System.out.println("Error killing FFmpeg processes: " + e.getMessage());
        }
        
        HttpSession oldSession = request.getSession(false);
        
        if (oldSession != null) {
            String sessionId = oldSession.getId();
            
            // Clean up all files for this session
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
                
                // Invalidate the old session
                oldSession.invalidate();
            } catch (IllegalStateException e) {
                System.out.println("Session already invalidated: " + sessionId);
            }
            
            System.out.println("Old session cleaned up: " + sessionId);
        }
        
        // Create a NEW session for fresh start
        HttpSession newSession = request.getSession(true);
        String newSessionId = newSession.getId();
        
        System.out.println("New session created: " + newSessionId);
        
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        response.getWriter().print("{\"success\": true, \"message\": \"Session cleared\", \"newSessionId\": \"" + newSessionId + "\"}");
        response.getWriter().flush();
    }
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        doPost(request, response);
    }
}