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
        
        HttpSession oldSession = request.getSession(false);
        
        if (oldSession != null) {
            String sessionId = oldSession.getId();
            
            // Kill any running FFmpeg processes for this session
            try {
                ProcessBuilder findProcess = new ProcessBuilder("sh", "-c", "ps aux | grep ffmpeg | grep " + sessionId + " | grep -v grep | awk '{print $2}'");
                Process ps = findProcess.start();
                BufferedReader reader = new BufferedReader(new InputStreamReader(ps.getInputStream()));
                String line;
                while ((line = reader.readLine()) != null && !line.trim().isEmpty()) {
                    String pid = line.trim();
                    System.out.println("Killing FFmpeg process (PID: " + pid + ") for session: " + sessionId);
                    Runtime.getRuntime().exec("kill -9 " + pid);
                }
                reader.close();
            } catch (Exception e) {
                System.out.println("Error killing FFmpeg process: " + e.getMessage());
            }
            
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