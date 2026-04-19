<!DOCTYPE html>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>
<%
    String errorMessage = (String) session.getAttribute("conversionError");
    if (errorMessage == null) {
        errorMessage = (String) request.getAttribute("javax.servlet.error.message");
    }
    if (errorMessage == null) {
        errorMessage = "An unexpected error occurred";
    }
%>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Error - Video Converter</title>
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
        
        .error-card {
            background: white;
            border-radius: 20px;
            padding: 50px;
            text-align: center;
            box-shadow: 0 20px 60px rgba(0,0,0,0.3);
            animation: shake 0.5s ease;
        }
        
        @keyframes shake {
            0%, 100% { transform: translateX(0); }
            25% { transform: translateX(-10px); }
            75% { transform: translateX(10px); }
        }
        
        .error-icon {
            font-size: 5rem;
            margin-bottom: 20px;
        }
        
        h2 {
            color: #c33;
            margin-bottom: 20px;
        }
        
        .error-message {
            background: #fee;
            padding: 20px;
            border-radius: 10px;
            margin: 30px 0;
            color: #c33;
            font-family: monospace;
            word-break: break-word;
        }
        
        .suggestions {
            text-align: left;
            background: #f8f9ff;
            padding: 20px;
            border-radius: 10px;
            margin: 20px 0;
        }
        
        .suggestions h4 {
            color: #667eea;
            margin-bottom: 15px;
        }
        
        .suggestions ul {
            margin-left: 20px;
            color: #666;
        }
        
        .suggestions li {
            margin: 8px 0;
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
        
        .btn-primary {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
        }
        
        .btn-primary:hover {
            transform: translateY(-2px);
            box-shadow: 0 10px 20px rgba(102,126,234,0.3);
        }
        
        .btn-secondary {
            background: #f0f0f0;
            color: #666;
        }
        
        .btn-secondary:hover {
            background: #e0e0e0;
        }
        
        @media (max-width: 768px) {
            .error-card {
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
        <div class="error-card">
            <div class="error-icon">❌</div>
            <h2>Conversion Failed</h2>
            
            <div class="error-message">
                <%= errorMessage %>
            </div>
            
            <div class="suggestions">
                <h4>📌 Possible Solutions:</h4>
                <ul>
                    <li>Make sure the video file is not corrupted</li>
                    <li>Try a different output format</li>
                    <li>Reduce the file size (max 500MB)</li>
                    <li>Try converting a shorter video</li>
                    <li>Check if FFmpeg is properly installed on the server</li>
                </ul>
            </div>
            
            <div class="button-group">
                <a href="${pageContext.request.contextPath}/" class="btn btn-primary">🔄 Try Again</a>
                <button onclick="clearAndRetry()" class="btn btn-secondary">🗑️ Clear & Start Over</button>
            </div>
        </div>
    </div>
    
    <jsp:include page="footer.jsp" />
    
    <script>
        function clearAndRetry() {
            fetch('${pageContext.request.contextPath}/clear', {
                method: 'POST'
            }).then(() => {
                window.location.href = '${pageContext.request.contextPath}/';
            });
        }
    </script>
</body>
</html>