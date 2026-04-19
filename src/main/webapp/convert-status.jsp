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
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Converting Video - Video Converter</title>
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
        
        .conversion-card {
            background: white;
            border-radius: 20px;
            padding: 50px;
            text-align: center;
            box-shadow: 0 20px 60px rgba(0,0,0,0.3);
            animation: fadeIn 0.5s ease;
        }
        
        @keyframes fadeIn {
            from {
                opacity: 0;
                transform: translateY(-20px);
            }
            to {
                opacity: 1;
                transform: translateY(0);
            }
        }
        
        .status-icon {
            font-size: 5rem;
            margin-bottom: 20px;
            animation: pulse 2s infinite;
        }
        
        @keyframes pulse {
            0%, 100% { transform: scale(1); }
            50% { transform: scale(1.1); }
        }
        
        h2 {
            color: #667eea;
            margin-bottom: 20px;
        }
        
        .progress-container {
            margin: 30px 0;
        }
        
        .progress-bar {
            width: 100%;
            height: 30px;
            background: #f0f0f0;
            border-radius: 15px;
            overflow: hidden;
            margin-bottom: 10px;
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
            font-size: 0.85rem;
        }
        
        .progress-text {
            color: #666;
            font-size: 0.9rem;
        }
        
        .file-details {
            background: #f8f9ff;
            padding: 20px;
            border-radius: 10px;
            margin: 20px 0;
            text-align: left;
        }
        
        .file-details p {
            margin: 8px 0;
            color: #666;
        }
        
        .file-details strong {
            color: #667eea;
        }
        
        .message {
            margin-top: 20px;
            padding: 15px;
            border-radius: 10px;
            background: #e8f0fe;
            color: #667eea;
        }
        
        .spinner {
            border: 4px solid #f3f3f3;
            border-top: 4px solid #667eea;
            border-radius: 50%;
            width: 50px;
            height: 50px;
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
        
        @media (max-width: 768px) {
            .conversion-card {
                padding: 30px 20px;
            }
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
                <p><strong>Original File:</strong> ${sessionScope.inputFileName}</p>
                <p><strong>From:</strong> ${sessionScope.originalFormat} → <strong>To:</strong> ${sessionScope.targetFormat}</p>
                <p><strong>File Size:</strong> 
                    <% 
                        Long fileSize = (Long) session.getAttribute("fileSize");
                        if (fileSize != null) {
                            out.print(String.format("%.2f", fileSize / (1024.0 * 1024)) + " MB");
                        } else {
                            out.print("Unknown");
                        }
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
                ⏳ Please wait while we convert your video. This may take a few minutes depending on file size.
            </div>
            
            <form id="conversionForm" action="${pageContext.request.contextPath}/convert" method="post" class="hidden-form"></form>
        </div>
    </div>
    
    <jsp:include page="footer.jsp" />
    
    <script>
    // Auto-submit the conversion form
    document.getElementById('conversionForm').submit();
    
    let progress = 0;
    const progressFill = document.getElementById('progressFill');
    const progressText = document.getElementById('progressText');
    
    function updateProgress() {
        fetch('${pageContext.request.contextPath}/convert')
            .then(response => {
                if (!response.ok) {
                    throw new Error('Network response was not ok');
                }
                return response.json();
            })
            .then(data => {
                console.log('Progress data:', data);
                if (data.progress && data.progress > progress) {
                    progress = data.progress;
                    progressFill.style.width = progress + '%';
                    progressFill.textContent = progress + '%';
                    progressText.textContent = 'Conversion in progress... ' + progress + '%';
                }
                
                // If completed, redirect to download
                if (data.status === 'completed') {
                    clearInterval(interval);
                    window.location.href = '${pageContext.request.contextPath}/download.jsp';
                }
                
                // If failed, redirect to error
                if (data.status === 'failed') {
                    clearInterval(interval);
                    window.location.href = '${pageContext.request.contextPath}/error.jsp';
                }
            })
            .catch(err => {
                console.log('Progress check error:', err);
                // Don't clear interval, just continue polling
            });
    }
    
    // Poll every 3 seconds
    const interval = setInterval(updateProgress, 3000);
    
    // Stop polling after 10 minutes (max conversion time)
    setTimeout(() => {
        clearInterval(interval);
    }, 600000);
    
    window.addEventListener('beforeunload', function(e) {
        e.preventDefault();
        e.returnValue = 'Conversion in progress. Are you sure you want to leave?';
    });
</script>
</body>
</html>