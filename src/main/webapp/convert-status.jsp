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
            animation: rotateAndPulse 2s ease-in-out infinite;
            display: inline-block;
        }
        
        @keyframes rotateAndPulse {
            0% { transform: rotate(0deg) scale(1); }
            25% { transform: rotate(15deg) scale(1.1); }
            50% { transform: rotate(0deg) scale(1.2); }
            75% { transform: rotate(-15deg) scale(1.1); }
            100% { transform: rotate(0deg) scale(1); }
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
            height: 30px;
            background: #f0f0f0;
            border-radius: 15px;
            overflow: hidden;
            box-shadow: inset 0 1px 3px rgba(0,0,0,0.1);
        }
        
        .progress-fill {
            width: 0%;
            height: 100%;
            background: linear-gradient(90deg, #667eea, #764ba2);
            transition: width 0.5s cubic-bezier(0.4, 0, 0.2, 1);
            display: flex;
            align-items: center;
            justify-content: center;
            color: white;
            font-weight: bold;
            font-size: 0.8rem;
            position: relative;
            overflow: hidden;
        }
        
        .progress-fill::after {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            background: linear-gradient(90deg, 
                rgba(255,255,255,0) 0%, 
                rgba(255,255,255,0.3) 50%, 
                rgba(255,255,255,0) 100%);
            animation: shimmer 1.5s infinite;
        }
        
        @keyframes shimmer {
            0% { transform: translateX(-100%); }
            100% { transform: translateX(100%); }
        }
        
        .progress-text {
            color: #666;
            font-size: 0.9rem;
            margin-top: 10px;
            font-weight: 500;
        }
        
        .file-details {
            background: linear-gradient(135deg, #f8f9ff 0%, #f0f2ff 100%);
            padding: 18px;
            border-radius: 15px;
            margin: 20px 0;
            text-align: left;
            border: 1px solid rgba(102,126,234,0.2);
        }
        
        .file-details p {
            margin: 8px 0;
            color: #555;
            font-size: 0.85rem;
            word-break: break-word;
        }
        
        .file-details strong {
            color: #667eea;
        }
        
        .message {
            margin-top: 20px;
            padding: 12px 20px;
            border-radius: 12px;
            background: #e8f0fe;
            color: #667eea;
            font-size: 0.9rem;
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 10px;
        }
        
        .spinner-container {
            margin: 25px auto;
            position: relative;
            width: 60px;
            height: 60px;
        }
        
        .spinner {
            position: absolute;
            width: 100%;
            height: 100%;
            border: 4px solid #f3f3f3;
            border-top: 4px solid #667eea;
            border-radius: 50%;
            animation: spin 1s linear infinite;
        }
        
        .spinner-inner {
            position: absolute;
            top: 15px;
            left: 15px;
            width: 30px;
            height: 30px;
            border: 3px solid #f3f3f3;
            border-bottom: 3px solid #764ba2;
            border-radius: 50%;
            animation: spinReverse 0.8s linear infinite;
        }
        
        @keyframes spin {
            0% { transform: rotate(0deg); }
            100% { transform: rotate(360deg); }
        }
        
        @keyframes spinReverse {
            0% { transform: rotate(0deg); }
            100% { transform: rotate(-360deg); }
        }
        
        .loading-dots {
            display: inline-flex;
            gap: 3px;
            margin-left: 5px;
        }
        
        .loading-dots span {
            width: 6px;
            height: 6px;
            background: #667eea;
            border-radius: 50%;
            animation: bounce 1.4s infinite ease-in-out both;
        }
        
        .loading-dots span:nth-child(1) { animation-delay: -0.32s; }
        .loading-dots span:nth-child(2) { animation-delay: -0.16s; }
        
        @keyframes bounce {
            0%, 80%, 100% { transform: scale(0); opacity: 0.3; }
            40% { transform: scale(1); opacity: 1; }
        }
        
        .time-elapsed {
            font-size: 0.8rem;
            color: #999;
            margin-top: 10px;
            font-family: monospace;
        }
        
        .hidden-form {
            display: none;
        }
        
        .button-group {
            display: flex;
            gap: 15px;
            justify-content: center;
            margin-top: 25px;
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
            background: linear-gradient(135deg, #4caf50 0%, #45a049 100%);
            color: white;
            display: none;
            animation: bounceIn 0.5s ease;
        }
        
        .btn-download:hover {
            transform: translateY(-2px);
            box-shadow: 0 10px 20px rgba(76,175,80,0.3);
        }
        
        .btn-new {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
        }
        
        .btn-new:hover {
            transform: translateY(-2px);
            box-shadow: 0 10px 20px rgba(102,126,234,0.3);
        }
        
        .btn-clear {
            background: #f44336;
            color: white;
        }
        
        .btn-clear:hover {
            background: #d32f2f;
            transform: translateY(-2px);
        }
        
        @keyframes bounceIn {
            0% { opacity: 0; transform: scale(0.8); }
            50% { opacity: 1; transform: scale(1.05); }
            100% { opacity: 1; transform: scale(1); }
        }
        
        .success-message {
            margin-top: 20px;
            padding: 12px;
            background: linear-gradient(135deg, #e8f5e9 0%, #c8e6c9 100%);
            border-radius: 10px;
            color: #2e7d32;
            font-size: 0.9rem;
            font-weight: 600;
            display: none;
            animation: bounceIn 0.5s ease;
        }
        
        @media (max-width: 480px) {
            .container { padding: 15px; }
            .file-details p { font-size: 0.75rem; }
            .spinner-container { width: 45px; height: 45px; }
            .spinner-inner { top: 10px; left: 10px; width: 25px; height: 25px; }
            .button-group { flex-direction: column; }
            .btn { width: 100%; }
        }
    </style>
</head>
<body>
    <jsp:include page="header.jsp" />
    
    <div class="container">
        <div class="conversion-card">
            <div class="status-icon" id="statusIcon">🔄</div>
            <h2 id="titleText">Converting Your Video</h2>
            
            <div class="file-details">
                <p><strong>📹 File:</strong> ${sessionScope.inputFileName}</p>
                <p><strong>🔄 From:</strong> ${sessionScope.originalFormat} → <strong>To:</strong> ${sessionScope.targetFormat}</p>
                <p><strong>💾 Size:</strong> 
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
                <div class="time-elapsed" id="timeElapsed">Elapsed: 0s</div>
            </div>
            
            <div class="spinner-container" id="spinnerContainer">
                <div class="spinner"></div>
                <div class="spinner-inner"></div>
            </div>
            
            <div class="message" id="messageBox">
                <span>⏳</span> Processing your video
                <div class="loading-dots">
                    <span>.</span><span>.</span><span>.</span>
                </div>
            </div>
            
            <div class="success-message" id="successMessage">
                ✅ Conversion completed successfully!
            </div>
            
            <div class="button-group">
                <a href="#" id="downloadBtn" class="btn btn-download" onclick="downloadFile(); return false;">⬇️ Download Converted Video</a>
                <a href="${pageContext.request.contextPath}/" class="btn btn-new">🔄 Convert Another Video</a>
                <button onclick="clearAndReset()" class="btn btn-clear">🗑️ Clear & Start Over</button>
            </div>
            
            <form id="conversionForm" action="${pageContext.request.contextPath}/convert" method="post" class="hidden-form"></form>
        </div>
    </div>
    
    <jsp:include page="footer.jsp" />
    
    <script>
    console.log("=== convert-status.jsp loaded ===");
    
    // Auto-submit the form to start conversion
    setTimeout(function() {
        console.log("Submitting conversion form...");
        document.getElementById('conversionForm').submit();
    }, 100);
    
    var conversionCompleted = false;
    var startTime = Date.now();
    var elapsedInterval;
    var checkInterval;
    
    var progressFill = document.getElementById('progressFill');
    var progressText = document.getElementById('progressText');
    var statusIcon = document.getElementById('statusIcon');
    var titleText = document.getElementById('titleText');
    var timeElapsed = document.getElementById('timeElapsed');
    var messageBox = document.getElementById('messageBox');
    var spinnerContainer = document.getElementById('spinnerContainer');
    var successMessage = document.getElementById('successMessage');
    var downloadBtn = document.getElementById('downloadBtn');
    
    // Update elapsed time
    function updateElapsedTime() {
        if (conversionCompleted) return;
        var elapsed = Math.floor((Date.now() - startTime) / 1000);
        var minutes = Math.floor(elapsed / 60);
        var seconds = elapsed % 60;
        if (minutes > 0) {
            timeElapsed.textContent = "Elapsed: " + minutes + "m " + seconds + "s";
        } else {
            timeElapsed.textContent = "Elapsed: " + seconds + "s";
        }
    }
    
    elapsedInterval = setInterval(updateElapsedTime, 1000);
    
    // Show download button when conversion completes
    function showDownloadButton() {
        if (conversionCompleted) return;
        conversionCompleted = true;
        
        if (checkInterval) clearInterval(checkInterval);
        clearInterval(elapsedInterval);
        
        console.log("Conversion completed! Showing download button...");
        
        statusIcon.innerHTML = '✅';
        statusIcon.style.animation = 'bounceIn 0.5s ease';
        titleText.textContent = 'Conversion Complete!';
        titleText.style.color = '#4caf50';
        progressFill.style.width = '100%';
        progressFill.textContent = '100%';
        progressText.textContent = 'Conversion completed successfully!';
        spinnerContainer.style.display = 'none';
        messageBox.style.display = 'none';
        successMessage.style.display = 'block';
        downloadBtn.style.display = 'inline-block';
        
        setTimeout(function() {
            downloadBtn.scrollIntoView({ behavior: 'smooth', block: 'center' });
        }, 500);
    }
    
    function showFailed() {
        if (conversionCompleted) return;
        conversionCompleted = true;
        
        if (checkInterval) clearInterval(checkInterval);
        clearInterval(elapsedInterval);
        
        statusIcon.innerHTML = '❌';
        titleText.textContent = 'Conversion Failed';
        titleText.style.color = '#c33';
        progressText.textContent = 'Conversion failed. Please try again.';
        messageBox.innerHTML = '<span>❌</span> Conversion failed. Please try again.';
        messageBox.style.background = '#fee';
        messageBox.style.color = '#c33';
        spinnerContainer.style.display = 'none';
        
        setTimeout(function() {
            window.location.href = '${pageContext.request.contextPath}/error.jsp';
        }, 2000);
    }
    
    // Check if conversion is complete - keep checking every 2 seconds until complete
    function checkCompletion() {
        if (conversionCompleted) return;
        
        console.log("Checking conversion status...");
        
        fetch('${pageContext.request.contextPath}/convert', {
            cache: 'no-store',
            headers: { 'Cache-Control': 'no-cache' }
        })
        .then(function(res) {
            return res.json();
        })
        .then(function(data) {
            console.log("Status check result:", data);
            
            // Update progress bar if progress available
            if (data.progress && data.progress > 0) {
                var currentProgress = data.progress;
                progressFill.style.width = currentProgress + '%';
                progressFill.textContent = currentProgress + '%';
                
                if (currentProgress < 10) progressText.textContent = 'Starting conversion engine...';
                else if (currentProgress < 25) progressText.textContent = 'Analyzing video file...';
                else if (currentProgress < 50) progressText.textContent = 'Converting video format...';
                else if (currentProgress < 75) progressText.textContent = 'Optimizing output quality...';
                else if (currentProgress < 100) progressText.textContent = 'Finalizing conversion...';
                else progressText.textContent = 'Conversion complete!';
            }
            
            // Check if completed
            if (data.complete === true) {
                if (data.success === true) {
                    showDownloadButton();
                } else {
                    showFailed();
                }
                return;
            }
            
            // Also check for old format (backward compatibility)
            if (data.status === 'completed' || data.success === true || data.progress === 100) {
                showDownloadButton();
                return;
            }
            
            // Not completed yet - continue checking
            if (data.status === 'failed') {
                showFailed();
            }
        })
        .catch(function(err) {
            console.log("Check error:", err);
        });
    }
    
    // Keep checking every 2 seconds until complete
    checkInterval = setInterval(checkCompletion, 2000);
    setTimeout(checkCompletion, 500);
    
    // Safety timeout - force error after 5 minutes
    setTimeout(function() {
        if (!conversionCompleted) {
            console.log("Safety timeout - conversion taking too long");
            if (checkInterval) clearInterval(checkInterval);
            window.location.href = '${pageContext.request.contextPath}/error.jsp';
        }
    }, 300000);
    
    // Download function
    function downloadFile() {
        console.log("Download button clicked");
        window.location.href = '${pageContext.request.contextPath}/download';
    }
    
    // Clear and reset function
    function clearAndReset() {
        console.log("Clearing session and resetting...");
        fetch('${pageContext.request.contextPath}/clear', { method: 'POST' })
            .then(function() { window.location.href = '${pageContext.request.contextPath}/'; })
            .catch(function() { window.location.href = '${pageContext.request.contextPath}/'; });
    }
    </script>
</body>
</html>