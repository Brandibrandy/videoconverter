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
        
        HttpSession session = request.getSession(false);
        
        if (session != null) {
            String sessionId = session.getId();
            
            // Clean up files for this session
            if (!FileUtil.cleanupSessionFiles(sessionId)) {
                response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
                response.setContentType("application/json");
                response.setCharacterEncoding("UTF-8");
                response.getWriter().print("{\"success\": false, \"message\": \"Session files could not be cleared.\"}");
                return;
            }
            
            // Clear all session attributes but DON'T invalidate
            session.removeAttribute("inputFile");
            session.removeAttribute("outputFile");
            session.removeAttribute("convertedFile");
            session.removeAttribute("inputFileName");
            session.removeAttribute("originalFormat");
            session.removeAttribute("targetFormat");
            session.removeAttribute("conversionStatus");
            session.removeAttribute("conversionProgress");
            session.removeAttribute("conversionProcessedSeconds");
            session.removeAttribute("conversionDurationSeconds");
            session.removeAttribute("convertedFileName");
            session.removeAttribute("convertedFileSize");
            session.removeAttribute("uploadSuccess");
            session.removeAttribute("conversionComplete");
            session.removeAttribute("conversionSuccess");
            session.removeAttribute("conversionError");
            session.removeAttribute("uniqueId");
            session.removeAttribute("metadata");
            session.removeAttribute("fileSize");
            
            System.out.println("Session cleared for: " + sessionId);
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