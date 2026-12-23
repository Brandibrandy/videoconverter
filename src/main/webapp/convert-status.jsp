<!DOCTYPE html>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    java.io.File inputFile = (java.io.File) session.getAttribute("inputFile");
    String targetFormat = (String) session.getAttribute("targetFormat");
    if (inputFile == null || !inputFile.exists() || targetFormat == null) {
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
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/site.css">
</head>
<body>
    <jsp:include page="header.jsp" />
    
    <div class="container">
        <div class="conversion-card">
            <div class="status-icon" id="statusIcon" aria-hidden="true"><svg class="icon icon-large" focusable="false"><use href="${pageContext.request.contextPath}/assets/icons.svg#refresh"></use></svg></div>
            <h2 id="titleText">Converting Your Video</h2>
            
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
                <div class="progress-bar" role="progressbar" aria-label="Video conversion progress" aria-valuemin="0" aria-valuemax="100" aria-valuetext="Waiting for conversion progress">
                    <div class="progress-fill is-indeterminate" id="progressFill"></div>
                </div>
                <div class="progress-text" id="progressText" role="status" aria-live="polite">Preparing your conversion...</div>
                <div class="time-elapsed" id="timeElapsed">Elapsed: 00:00</div>
            </div>
            
            <div class="spinner-container" id="spinnerContainer">
                <div class="spinner"></div>
                <div class="spinner-inner"></div>
            </div>
            
            <div class="message" id="messageBox" role="status" aria-live="polite">
                <span class="status-inline-icon" aria-hidden="true"><svg class="icon" focusable="false"><use href="${pageContext.request.contextPath}/assets/icons.svg#refresh"></use></svg></span> Processing your video
                <div class="loading-dots">
                    <span>.</span><span>.</span><span>.</span>
                </div>
            </div>
            
            <div class="success-message" id="successMessage" role="status" aria-live="polite">
                <svg class="icon" aria-hidden="true" focusable="false"><use href="${pageContext.request.contextPath}/assets/icons.svg#check-circle"></use></svg> Conversion completed successfully!
            </div>
            
            <div class="button-group">
                <a href="#" id="downloadBtn" class="btn btn-download" onclick="downloadFile(); return false;"><svg class="icon" aria-hidden="true" focusable="false"><use href="${pageContext.request.contextPath}/assets/icons.svg#download"></use></svg> Download Converted Video</a>
                <a href="${pageContext.request.contextPath}/" class="btn btn-new"><svg class="icon" aria-hidden="true" focusable="false"><use href="${pageContext.request.contextPath}/assets/icons.svg#refresh"></use></svg> Convert Another Video</a>
                <button type="button" onclick="clearAndReset()" class="btn btn-clear"><svg class="icon" aria-hidden="true" focusable="false"><use href="${pageContext.request.contextPath}/assets/icons.svg#trash"></use></svg> Clear &amp; Start Over</button>
            </div>
        </div>
    </div>
    
    <jsp:include page="footer.jsp" />
    
    <script>
        let conversionFinished = false;
        let pollFailures = 0;
        let elapsedInterval;
        let pollTimeout;
        let latestProgressPercent = 0;
        const startedAt = Date.now();
        const progressFill = document.getElementById('progressFill');
        const progressText = document.getElementById('progressText');
        const statusIcon = document.getElementById('statusIcon');
        const titleText = document.getElementById('titleText');
        const timeElapsed = document.getElementById('timeElapsed');
        const messageBox = document.getElementById('messageBox');
        const spinnerContainer = document.getElementById('spinnerContainer');
        const successMessage = document.getElementById('successMessage');
        const downloadBtn = document.getElementById('downloadBtn');

        function updateElapsedTime() {
            if (conversionFinished) return;
            const elapsed = Math.floor((Date.now() - startedAt) / 1000);
            let label = 'Elapsed: ' + formatMediaTime(elapsed);
            if (latestProgressPercent >= 2 && elapsed >= 5) {
                const remaining = Math.ceil(elapsed * (100 - latestProgressPercent) / latestProgressPercent);
                label += ' · About ' + formatMediaTime(remaining) + ' remaining';
            }
            timeElapsed.textContent = label;
        }

        function formatMediaTime(seconds) {
            const totalSeconds = Math.max(0, Math.floor(seconds));
            const hours = Math.floor(totalSeconds / 3600);
            const minutes = Math.floor((totalSeconds % 3600) / 60);
            const remainingSeconds = totalSeconds % 60;
            const padded = value => String(value).padStart(2, '0');
            return hours > 0
                ? hours + ':' + padded(minutes) + ':' + padded(remainingSeconds)
                : padded(minutes) + ':' + padded(remainingSeconds);
        }

        function updateConversionProgress(data) {
            const processedSeconds = Number(data.processedSeconds);
            const durationSeconds = Number(data.durationSeconds);
            if (!Number.isFinite(processedSeconds) || processedSeconds <= 0) return;

            if (Number.isFinite(durationSeconds) && durationSeconds > 0) {
                const reportedProgress = Math.max(0, Math.min(99, Math.floor(Number(data.progress) || 0)));
                latestProgressPercent = Math.max(latestProgressPercent, reportedProgress);
                progressFill.classList.remove('is-indeterminate');
                progressFill.style.width = latestProgressPercent + '%';
                progressFill.textContent = '';
                progressFill.parentElement.setAttribute('aria-valuenow', String(latestProgressPercent));
                progressFill.parentElement.setAttribute('aria-valuetext', latestProgressPercent + '% complete');
                progressText.textContent = latestProgressPercent + '% complete · ' +
                    formatMediaTime(processedSeconds) + ' / ' + formatMediaTime(durationSeconds) + ' of video';
            } else {
                progressText.textContent = 'Processed ' + formatMediaTime(processedSeconds) + ' of video';
            }
        }

        function finishConversion() {
            if (conversionFinished) return;
            conversionFinished = true;
            latestProgressPercent = 100;
            clearInterval(elapsedInterval);
            clearTimeout(pollTimeout);
            statusIcon.innerHTML = '<svg class="icon icon-large" aria-hidden="true" focusable="false"><use href="${pageContext.request.contextPath}/assets/icons.svg#check-circle"></use></svg>';
            titleText.textContent = 'Conversion complete!';
            titleText.style.color = '#17603d';
            progressFill.style.width = '100%';
            progressFill.textContent = '100%';
            progressFill.parentElement.setAttribute('aria-valuenow', '100');
            progressFill.parentElement.removeAttribute('aria-valuetext');
            progressFill.classList.remove('is-indeterminate');
            progressText.textContent = 'Conversion completed successfully.';
            spinnerContainer.style.display = 'none';
            messageBox.style.display = 'none';
            successMessage.style.display = 'block';
            downloadBtn.style.display = 'inline-block';
            if (window.showAppNotification) window.showAppNotification('Video conversion completed successfully.', 'success');
        }

        function failConversion(message) {
            if (conversionFinished) return;
            conversionFinished = true;
            clearInterval(elapsedInterval);
            clearTimeout(pollTimeout);
            statusIcon.innerHTML = '<svg class="icon icon-large" aria-hidden="true" focusable="false"><use href="${pageContext.request.contextPath}/assets/icons.svg#alert"></use></svg>';
            titleText.textContent = 'Conversion could not finish';
            titleText.style.color = '#8d2925';
            progressText.textContent = message;
            messageBox.textContent = message;
            messageBox.setAttribute('role', 'alert');
            messageBox.setAttribute('aria-live', 'assertive');
            messageBox.style.color = '#8d1d1d';
            messageBox.style.background = '#fff0ef';
            spinnerContainer.style.display = 'none';
            if (window.showAppNotification) window.showAppNotification(message, 'error');
        }

        async function pollConversion() {
            if (conversionFinished) return;
            try {
                const response = await fetch('${pageContext.request.contextPath}/convert', {
                    cache: 'no-store',
                    headers: { 'Cache-Control': 'no-cache' }
                });
                if (!response.ok) throw new Error('Status unavailable');
                const data = await response.json();
                pollFailures = 0;
                updateConversionProgress(data);
                if (data.status === 'completed' || data.success === true) {
                    finishConversion();
                } else if (data.status === 'failed') {
                    failConversion('The video could not be converted. Try again or choose a different output format.');
                } else {
                    pollTimeout = setTimeout(pollConversion, 1200);
                }
            } catch (error) {
                pollFailures++;
                if (pollFailures >= 3) {
                    failConversion('We could not check the conversion status. Check your connection and try again.');
                } else {
                    pollTimeout = setTimeout(pollConversion, 1000);
                }
            }
        }

        async function startConversion() {
            try {
                const response = await fetch('${pageContext.request.contextPath}/convert', {
                    method: 'POST',
                    headers: { 'Content-Type': 'application/x-www-form-urlencoded' }
                });
                if (!response.ok) throw new Error('Conversion unavailable');
                const data = await response.json();
                if (data.started === true) {
                    pollConversion();
                } else if (data.success === true) {
                    finishConversion();
                } else {
                    failConversion('The conversion could not be started. Please try again.');
                }
            } catch (error) {
                failConversion('The conversion could not be started. Check your connection and try again.');
            }
        }

        function downloadFile() {
            window.location.href = '${pageContext.request.contextPath}/download';
        }

        async function clearAndReset() {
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

        elapsedInterval = setInterval(updateElapsedTime, 1000);
        startConversion();
    </script>
</body>
</html>