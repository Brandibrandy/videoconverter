<!DOCTYPE html>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    Boolean uploadSuccess = (Boolean) session.getAttribute("uploadSuccess");
    if (uploadSuccess == null || !uploadSuccess) {
        response.sendRedirect(request.getContextPath() + "/");
        return;
    }
%>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0, user-scalable=yes">
    <title>Converting Video - Video Converter</title>
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }
        
        body {
            font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            min-height: 100vh;
        }
        
        .container {
            max-width: 600px;
            margin: 0 auto;
            padding: 20px;
        }
        
        .conversion-card {
            background: white;
            border-radius: 20px;
            padding: clamp(25px, 6vw, 40px);
            text-align: center;
            box-shadow: 0 20px 60px rgba(0,0,0,0.3);
            animation: fadeIn 0.5s ease;
        }
        
        @keyframes fadeIn {
            from { opacity: 0; transform: translateY(-20px); }
            to { opacity: 1; transform: translateY(0); }
        }
        
        .status-icon {
            font-size: clamp(3rem, 10vw, 5rem);
            margin-bottom: 20px;
            animation: pulse 1.5s infinite;
        }
        
        @keyframes pulse {
            0%, 100% { transform: scale(1); }
            50% { transform: scale(1.1); }
        }
        
        h2 {
            color: #667eea;
            margin-bottom: 20px;
            font-size: clamp(1.3rem, 5vw, 1.8rem);
        }
        
        .progress-container {
            margin: 25px 0;
        }
        
        .progress-bar {
            width: 100%;
            height: 25px;
            background: #f0f0f0;
            border-radius: 12px;
            overflow: hidden;
        }
        
        .progress-fill {
            width: 0%;
            height: 100%;
            background: linear-gradient(90deg, #667eea, #764ba2);
            transition: width 0.3s ease;
            display: flex;
            align-items: center;
            justify-content: center;
            color: white;
            font-weight: bold;
            font-size: 0.75rem;
        }
        
        .progress-text {
            color: #666;
            font-size: 0.85rem;
            margin-top: 8px;
        }
        
        .file-details {
            background: #f8f9ff;
            padding: 15px;
            border-radius: 12px;
            margin: 20px 0;
            text-align: left;
        }
        
        .file-details p {
            margin: 6px 0;
            color: #666;
            font-size: 0.85rem;
            word-break: break-word;
        }
        
        .file-details strong {
            color: #667eea;
        }
        
        .message {
            margin-top: 20px;
            padding: 12px;
            border-radius: 10px;
            background: #e8f0fe;
            color: #667eea;
            font-size: 0.85rem;
        }
        
        .spinner {
            border: 3px solid #f3f3f3;
            border-top: 3px solid #667eea;
            border-radius: 50%;
            width: 40px;
            height: 40px;
            animation: spin 1s linear infinite;
            margin: 20px auto;
        }
        
        @keyframes spin {
            0% { transform: rotate(0deg); }
            100% { transform: rotate(360deg); }
        }
        
        .hidden-form {
            display: none;
        }
        
        .redirect-message {
            margin-top: 20px;
            padding: 10px;
            background: #e8f5e9;
            border-radius: 8px;
            color: #4caf50;
            font-size: 0.9rem;
            display: none;
        }
        
        @media (max-width: 480px) {
            .container { padding: 15px; }
            .file-details p { font-size: 0.75rem; }
        }
    </style>
</head>
<body>
    <jsp:include page="header.jsp" />
    
    <div class="container">
        <div class="conversion-card">
            <div class="status-icon">🔄</div>
            <h2>Converting Your Video</h2>
            
            <div class="file-details">
                <p><strong>File:</strong> ${sessionScope.inputFileName}</p>
                <p><strong>From:</strong> ${sessionScope.originalFormat} → <strong>To:</strong> ${sessionScope.targetFormat}</p>
                <p><strong>Size:</strong> 
                    <% 
                        Long fileSize = (Long) session.getAttribute("fileSize");
                        if (fileSize != null) {
                            out.print(String.format("%.2f", fileSize / (1024.0 * 1024)) + " MB");
                        } else { out.print("Unknown"); }
                    %>
                </p>
            </div>
            
            <div class="progress-container">
                <div class="progress-bar">
                    <div class="progress-fill" id="progressFill">0%</div>
                </div>
                <div class="progress-text" id="progressText">Starting conversion...</div>
            </div>
            
            <div class="spinner"></div>
            <div class="message">
                ⏳ Please wait... This usually takes 30-60 seconds.
            </div>
            
            <div class="redirect-message" id="redirectMessage">
                ✅ Conversion complete! Redirecting to download...
            </div>
            
            <form id="conversionForm" action="${pageContext.request.contextPath}/convert" method="post" class="hidden-form"></form>
        </div>
    </div>
    
    <jsp:include page="footer.jsp" />
    
    <script>
        console.log("=== convert-status.jsp loaded ===");
        
        // Auto-submit the form to start conversion
        setTimeout(() => {
            console.log("Submitting conversion form...");
            document.getElementById('conversionForm').submit();
        }, 100);
        
        let progress = 0;
        let redirectDone = false;
        let checkCount = 0;
        const progressFill = document.getElementById('progressFill');
        const progressText = document.getElementById('progressText');
        const redirectMessage = document.getElementById('redirectMessage');
        
        function updateProgress() {
            if (redirectDone) return;
            checkCount++;
            
            console.log("Checking progress (attempt " + checkCount + ")...");
            
            fetch('${pageContext.request.contextPath}/convert')
                .then(res => {
                    console.log("Response status:", res.status);
                    if (!res.ok) {
                        throw new Error('HTTP error ' + res.status);
                    }
                    return res.json();
                })
                .then(data => {
                    console.log("Progress data:", data);
                    
                    if (data.progress && data.progress > progress) {
                        progress = data.progress;
                        progressFill.style.width = progress + '%';
                        progressFill.textContent = progress + '%';
                        progressText.textContent = 'Converting... ' + progress + '%';
                    }
                    
                    // Check if completed
                    if (data.status === 'completed' || data.success === true) {
                        console.log("Conversion completed! Redirecting to download...");
                        redirectDone = true;
                        clearInterval(interval);
                        redirectMessage.style.display = 'block';
                        setTimeout(() => {
                            window.location.href = '${pageContext.request.contextPath}/download.jsp';
                        }, 1000);
                    }
                    
                    // Check if failed
                    if (data.status === 'failed') {
                        console.log("Conversion failed!");
                        redirectDone = true;
                        clearInterval(interval);
                        window.location.href = '${pageContext.request.contextPath}/error.jsp';
                    }
                })
                .catch(err => {
                    console.log('Polling error:', err.message);
                    // Don't clear interval, just continue polling
                });
        }
        
        // Poll every 2 seconds
        const interval = setInterval(updateProgress, 2000);
        setTimeout(updateProgress, 1000);
        
        // Stop polling after 2 minutes
        setTimeout(() => {
            clearInterval(interval);
            if (!redirectDone) {
                console.log("Polling timeout - redirecting to error");
                window.location.href = '${pageContext.request.contextPath}/error.jsp';
            }
        }, 120000);
    </script>
</body>
</html>