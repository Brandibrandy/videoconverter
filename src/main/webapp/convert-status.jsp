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
        
        /* Animated Status Icon */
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
            animation: fadeInUp 0.5s ease;
        }
        
        @keyframes fadeInUp {
            from { opacity: 0; transform: translateY(20px); }
            to { opacity: 1; transform: translateY(0); }
        }
        
        /* Progress Bar Container */
        .progress-container {
            margin: 25px 0;
            animation: slideInLeft 0.5s ease;
        }
        
        @keyframes slideInLeft {
            from { opacity: 0; transform: translateX(-20px); }
            to { opacity: 1; transform: translateX(0); }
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
        
        /* Shimmer effect on progress bar */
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
        
        /* File Details Card */
        .file-details {
            background: linear-gradient(135deg, #f8f9ff 0%, #f0f2ff 100%);
            padding: 18px;
            border-radius: 15px;
            margin: 20px 0;
            text-align: left;
            animation: slideInRight 0.5s ease;
            border: 1px solid rgba(102,126,234,0.2);
        }
        
        @keyframes slideInRight {
            from { opacity: 0; transform: translateX(20px); }
            to { opacity: 1; transform: translateX(0); }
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
        
        /* Message Box */
        .message {
            margin-top: 20px;
            padding: 12px 20px;
            border-radius: 12px;
            background: #e8f0fe;
            color: #667eea;
            font-size: 0.9rem;
            animation: fadeInUp 0.5s ease 0.2s both;
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 10px;
        }
        
        /* Enhanced Spinner */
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
        
        /* Pulsing dots animation */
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
        
        /* Redirect Message */
        .redirect-message {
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
        
        @keyframes bounceIn {
            0% { opacity: 0; transform: scale(0.8); }
            50% { opacity: 1; transform: scale(1.05); }
            100% { opacity: 1; transform: scale(1); }
        }
        
        /* Time elapsed display */
        .time-elapsed {
            font-size: 0.8rem;
            color: #999;
            margin-top: 10px;
            font-family: monospace;
        }
        
        .hidden-form {
            display: none;
        }
        
        @media (max-width: 480px) {
            .container { padding: 15px; }
            .file-details p { font-size: 0.75rem; }
            .spinner-container { width: 45px; height: 45px; }
            .spinner-inner { top: 10px; left: 10px; width: 25px; height: 25px; }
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
                <div class="progress-text" id="progressText">Initializing conversion...</div>
                <div class="time-elapsed" id="timeElapsed">Elapsed: 0s</div>
            </div>
            
            <div class="spinner-container">
                <div class="spinner"></div>
                <div class="spinner-inner"></div>
            </div>
            
            <div class="message" id="messageBox">
                <span>⏳</span> Processing your video
                <div class="loading-dots">
                    <span>.</span><span>.</span><span>.</span>
                </div>
            </div>
            
            <div class="redirect-message" id="redirectMessage">
                ✅ Conversion complete! Redirecting to download page...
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
        let startTime = Date.now();
        let elapsedInterval;
        
        const progressFill = document.getElementById('progressFill');
        const progressText = document.getElementById('progressText');
        const redirectMessage = document.getElementById('redirectMessage');
        const statusIcon = document.getElementById('statusIcon');
        const titleText = document.getElementById('titleText');
        const timeElapsed = document.getElementById('timeElapsed');
        const messageBox = document.getElementById('messageBox');
        
        // Update elapsed time
        function updateElapsedTime() {
            if (redirectDone) return;
            const elapsed = Math.floor((Date.now() - startTime) / 1000);
            timeElapsed.textContent = `Elapsed: ${elapsed}s`;
        }
        
        elapsedInterval = setInterval(updateElapsedTime, 1000);
        
        // Change status icon based on progress
        function updateStatusIcon(currentProgress) {
            if (currentProgress >= 100) {
                statusIcon.innerHTML = '✅';
                statusIcon.style.animation = 'bounceIn 0.5s ease';
                titleText.textContent = 'Conversion Complete!';
                titleText.style.color = '#4caf50';
            } else if (currentProgress >= 50) {
                statusIcon.innerHTML = '⚡';
                messageBox.innerHTML = '<span>⚡</span> Almost there! Finalizing your video<div class="loading-dots"><span>.</span><span>.</span><span>.</span></div>';
            } else if (currentProgress >= 25) {
                statusIcon.innerHTML = '🎬';
                messageBox.innerHTML = '<span>🎬</span> Encoding video<div class="loading-dots"><span>.</span><span>.</span><span>.</span></div>';
            } else if (currentProgress >= 10) {
                statusIcon.innerHTML = '🔄';
                messageBox.innerHTML = '<span>🔄</span> Processing your video<div class="loading-dots"><span>.</span><span>.</span><span>.</span></div>';
            }
        }
        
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
                        // Smooth animation for progress bar
                        progressFill.style.width = progress + '%';
                        progressFill.textContent = progress + '%';
                        
                        // Update progress text with more descriptive messages
                        if (progress < 10) {
                            progressText.textContent = 'Starting conversion engine...';
                        } else if (progress < 25) {
                            progressText.textContent = 'Analyzing video file...';
                        } else if (progress < 50) {
                            progressText.textContent = 'Converting video format...';
                        } else if (progress < 75) {
                            progressText.textContent = 'Optimizing output quality...';
                        } else if (progress < 100) {
                            progressText.textContent = 'Finalizing conversion...';
                        } else {
                            progressText.textContent = 'Conversion complete!';
                        }
                        
                        // Update status icon based on progress
                        updateStatusIcon(progress);
                    }
                    
                    // Check if completed (by status or success flag)
                    if (data.status === 'completed' || data.success === true) {
                        console.log("Conversion completed! Redirecting to download...");
                        redirectDone = true;
                        clearInterval(interval);
                        clearInterval(elapsedInterval);
                        
                        // Update UI for completion
                        progressFill.style.width = '100%';
                        progressFill.textContent = '100%';
                        progressText.textContent = 'Conversion complete! Redirecting...';
                        statusIcon.innerHTML = '✅';
                        titleText.textContent = 'Conversion Complete!';
                        titleText.style.color = '#4caf50';
                        
                        redirectMessage.style.display = 'block';
                        setTimeout(() => {
                            window.location.href = '${pageContext.request.contextPath}/download.jsp';
                        }, 1500);
                    }
                    
                    // Check if failed
                    if (data.status === 'failed') {
                        console.log("Conversion failed!");
                        redirectDone = true;
                        clearInterval(interval);
                        clearInterval(elapsedInterval);
                        statusIcon.innerHTML = '❌';
                        titleText.textContent = 'Conversion Failed';
                        titleText.style.color = '#c33';
                        progressText.textContent = 'Conversion failed. Redirecting...';
                        messageBox.innerHTML = '<span>❌</span> Conversion failed. Please try again.';
                        messageBox.style.background = '#fee';
                        messageBox.style.color = '#c33';
                        
                        setTimeout(() => {
                            window.location.href = '${pageContext.request.contextPath}/error.jsp';
                        }, 2000);
                    }
                })
                .catch(err => {
                    console.log('Polling error:', err.message);
                    // If we've been polling for more than 10 seconds and still no response, 
                    // try to check the conversion status differently
                    if (checkCount > 15 && progress === 0) {
                        console.log("Long polling with no progress, checking alternative...");
                        // Force a redirect to check status via session
                        fetch('${pageContext.request.contextPath}/download.jsp', { method: 'HEAD' })
                            .then(() => {
                                if (!redirectDone) {
                                    window.location.href = '${pageContext.request.contextPath}/download.jsp';
                                }
                            })
                            .catch(() => {});
                    }
                });
        }
        
        // Poll every 1.5 seconds for smoother updates
        const interval = setInterval(updateProgress, 1500);
        setTimeout(updateProgress, 500);
        
        // Stop polling after 2 minutes (safety)
        setTimeout(() => {
            clearInterval(interval);
            clearInterval(elapsedInterval);
            if (!redirectDone) {
                console.log("Polling timeout - checking if conversion completed");
                // Try one final check
                fetch('${pageContext.request.contextPath}/download.jsp', { method: 'HEAD' })
                    .then(() => {
                        if (!redirectDone) {
                            window.location.href = '${pageContext.request.contextPath}/download.jsp';
                        }
                    })
                    .catch(() => {
                        if (!redirectDone) {
                            window.location.href = '${pageContext.request.contextPath}/error.jsp';
                        }
                    });
            }
        }, 120000);
    </script>
</body>
</html>