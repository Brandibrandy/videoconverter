<!DOCTYPE html>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>
<%
    String conversionStatus = (String) session.getAttribute("conversionStatus");
    Boolean conversionNeeded = (Boolean) session.getAttribute("conversionNeeded");
    
    if (conversionStatus == null && (conversionNeeded == null || !conversionNeeded)) {
        response.sendRedirect(request.getContextPath() + "/");
        return;
    }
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
        
        .btn-clear {
            background: #fee;
            color: #c33;
        }
        
        .btn-clear:hover {
            background: #fdd;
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
</head>
<body>
    <jsp:include page="header.jsp" />
    
    <div class="container">
        <div class="success-card">
            <div class="success-icon">✅</div>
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
                        } else {
                            out.print("Unknown");
                        }
                    %>
                </p>
            </div>
            
            <div class="video-preview">
                <video controls>
                    <source src="${pageContext.request.contextPath}/download" type="<%= com.videoconverter.util.FileUtil.getMimeType((String)session.getAttribute("targetFormat")) %>">
                    Your browser does not support the video tag.
                </video>
            </div>
            
            <div class="button-group">
                <a href="${pageContext.request.contextPath}/download" class="btn btn-download" download>⬇️ Download Video</a>
                <a href="${pageContext.request.contextPath}/" class="btn btn-new">🔄 Convert Another</a>
                <button onclick="clearAndNew()" class="btn btn-clear">🗑️ Clear & Start Over</button>
            </div>
            
            <div class="info-note">
                💡 The converted file will be automatically deleted after 1 hour for security and storage management.
            </div>
        </div>
    </div>
    
    <jsp:include page="footer.jsp" />
    
    <script>
        function clearAndNew() {
            if (confirm('This will clear your current conversion and start fresh. Continue?')) {
                fetch('${pageContext.request.contextPath}/clear', {
                    method: 'POST'
                }).then(() => {
                    window.location.href = '${pageContext.request.contextPath}/';
                });
            }
        }
    </script>
</body>
</html>