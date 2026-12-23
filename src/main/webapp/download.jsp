<!DOCTYPE html>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.io.File" %>
<%@ page import="com.videoconverter.util.FileUtil" %>
<%
    String conversionStatus = (String) session.getAttribute("conversionStatus");
    File convertedFile = (File) session.getAttribute("convertedFile");
    String outputFormat = (String) session.getAttribute("targetFormat");
    String outputMimeType = outputFormat == null ? "application/octet-stream" : FileUtil.getMimeType(outputFormat);
    
    System.out.println("=== download.jsp loaded ===");
    System.out.println("Conversion status: " + conversionStatus);
    System.out.println("Converted file from session: " + convertedFile);
    
    // If conversion status is not completed, try to get from map via a direct check
    if (conversionStatus == null || !"completed".equals(conversionStatus)) {
        // Try to check if there's a completed conversion by calling the convert servlet
        // This will force the session to be updated from the map
        System.out.println("Conversion not completed in session, will try to redirect to status page");
        response.sendRedirect(request.getContextPath() + "/convert-status.jsp");
        return;
    }
    
    if (convertedFile == null || !convertedFile.exists()) {
        System.out.println("Converted file not found in session!");
        response.sendRedirect(request.getContextPath() + "/error.jsp");
        return;
    }
    
    System.out.println("Download file exists: " + convertedFile.getAbsolutePath());
    System.out.println("File size: " + convertedFile.length() + " bytes");
%>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Download Converted Video - Video Converter</title>
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }
        
        body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            min-height: 100vh;
        }
        
        .container {
            max-width: 800px;
            margin: 0 auto;
            padding: 40px 20px;
        }
        
        .success-card {
            background: white;
            border-radius: 20px;
            padding: 50px;
            text-align: center;
            box-shadow: 0 20px 60px rgba(0,0,0,0.3);
            animation: slideUp 0.5s ease;
        }
        
        @keyframes slideUp {
            from {
                opacity: 0;
                transform: translateY(50px);
            }
            to {
                opacity: 1;
                transform: translateY(0);
            }
        }
        
        .success-icon {
            font-size: 5rem;
            margin-bottom: 20px;
            animation: bounce 1s ease;
        }
        
        @keyframes bounce {
            0%, 100% { transform: translateY(0); }
            50% { transform: translateY(-20px); }
        }
        
        h2 {
            color: #4caf50;
            margin-bottom: 10px;
        }
        
        .subtitle {
            color: #666;
            margin-bottom: 30px;
        }
        
        .file-info {
            background: #f8f9ff;
            padding: 25px;
            border-radius: 15px;
            margin: 30px 0;
            text-align: left;
        }
        
        .file-info p {
            margin: 10px 0;
            color: #666;
        }
        
        .file-info strong {
            color: #667eea;
        }
        
        .button-group {
            display: flex;
            gap: 15px;
            justify-content: center;
            margin-top: 20px;
            flex-wrap: wrap;
        }
        
        .btn {
            padding: 12px 30px;
            border: none;
            border-radius: 10px;
            font-size: 1rem;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.3s ease;
            text-decoration: none;
            display: inline-block;
        }
        
        .btn-download {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
        }
        
        .btn-download:hover {
            transform: translateY(-2px);
            box-shadow: 0 10px 20px rgba(102,126,234,0.3);
        }
        
        .btn-new {
            background: #f0f0f0;
            color: #666;
        }
        
        .btn-new:hover {
            background: #e0e0e0;
            transform: translateY(-2px);
        }
        
        .video-preview {
            margin: 20px 0;
            border-radius: 10px;
            overflow: hidden;
            background: #000;
        }
        
        video {
            width: 100%;
            max-height: 300px;
        }
        
        .info-note {
            margin-top: 20px;
            padding: 10px;
            background: #fff3cd;
            border-radius: 8px;
            color: #856404;
            font-size: 0.85rem;
        }
        
        @media (max-width: 768px) {
            .success-card {
                padding: 30px 20px;
            }
            
            .button-group {
                flex-direction: column;
            }
            
            .btn {
                width: 100%;
            }
        }
    </style>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/site.css">
</head>
<body>
    <jsp:include page="header.jsp" />
    
    <div class="container">
        <div class="success-card">
            <div class="success-icon"><svg class="icon icon-large" aria-hidden="true" focusable="false"><use href="${pageContext.request.contextPath}/assets/icons.svg#check-circle"></use></svg></div>
            <h2>Conversion Complete!</h2>
            <p class="subtitle">Your video has been successfully converted</p>
            
            <div class="file-info">
                <p><strong>Original File:</strong> ${sessionScope.inputFileName}</p>
                <p><strong>Converted From:</strong> ${sessionScope.originalFormat} → <strong>To:</strong> ${sessionScope.targetFormat}</p>
                <p><strong>Converted Size:</strong> 
                    <% 
                        Long convertedSize = (Long) session.getAttribute("convertedFileSize");
                        if (convertedSize != null) {
                            out.print(String.format("%.2f MB", convertedSize / (1024.0 * 1024)));
                        } else if (convertedFile != null) {
                            out.print(String.format("%.2f MB", convertedFile.length() / (1024.0 * 1024)));
                        } else {
                            out.print("Unknown");
                        }
                    %>
                </p>
            </div>
            
            <div class="video-preview">
                <% if ("gif".equalsIgnoreCase(outputFormat)) { %>
                <img src="${pageContext.request.contextPath}/download?preview=1" alt="Preview of the converted animated GIF">
                <% } else { %>
                <video controls>
                    <source src="${pageContext.request.contextPath}/download?preview=1" type="<%= outputMimeType %>">
                    Your browser does not support the video tag.
                </video>
                <% } %>
            </div>
            
            <div class="button-group">
                <a href="${pageContext.request.contextPath}/download" class="btn btn-download"><svg class="icon" aria-hidden="true" focusable="false"><use href="${pageContext.request.contextPath}/assets/icons.svg#download"></use></svg> Download Video</a>
                <button type="button" class="btn btn-new" onclick="clearAndStartAnother()"><svg class="icon" aria-hidden="true" focusable="false"><use href="${pageContext.request.contextPath}/assets/icons.svg#refresh"></use></svg> Convert Another</button>
            </div>
            
            <div class="info-note">
                Files are stored temporarily in this session. Use “Convert Another” to clear the session files.
            </div>
        </div>
    </div>
    
    <jsp:include page="footer.jsp" />
    <script>
        async function clearAndStartAnother() {
            try {
                const response = await fetch('${pageContext.request.contextPath}/clear', { method: 'POST' });
                if (!response.ok) throw new Error('Session could not be cleared.');
                window.location.href = '${pageContext.request.contextPath}/';
            } catch (error) {
                if (window.showAppNotification) {
                    window.showAppNotification('We could not clear this session. Please try again.', 'error');
                }
            }
        }
    </script>
</body>
</html>