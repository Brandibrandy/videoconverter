<!DOCTYPE html>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    // Clear any previous session attributes for fresh start
    session.removeAttribute("uploadSuccess");
    session.removeAttribute("conversionStatus");
    session.removeAttribute("conversionError");
    session.removeAttribute("conversionProgress");
    session.removeAttribute("conversionComplete");
%>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0, user-scalable=yes">
    <meta name="theme-color" content="#667eea">
    <meta name="description" content="Free online video converter. Convert MP4, MOV, AVI, MKV, WEBM, GIF, FLV, 3GP, MPG. Fast, secure, and no registration required.">
    <title>Video Converter - Convert Any Video Format Online Free</title>
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }
        
        body {
            font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, 'Helvetica Neue', Arial, sans-serif;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            min-height: 100vh;
            color: #333;
        }
        
        .container {
            max-width: 700px;
            margin: 0 auto;
            padding: 20px;
        }
        
        /* Header Styles */
        .header {
            text-align: center;
            padding: 30px 20px;
            color: white;
        }
        
        .header h1 {
            font-size: clamp(1.8rem, 6vw, 2.5rem);
            margin-bottom: 10px;
            animation: fadeInDown 0.6s ease;
        }
        
        .header p {
            font-size: clamp(0.9rem, 4vw, 1.1rem);
            opacity: 0.9;
            animation: fadeInUp 0.6s ease;
        }
        
        @keyframes fadeInDown {
            from { opacity: 0; transform: translateY(-30px); }
            to { opacity: 1; transform: translateY(0); }
        }
        
        @keyframes fadeInUp {
            from { opacity: 0; transform: translateY(30px); }
            to { opacity: 1; transform: translateY(0); }
        }
        
        /* Main Card */
        .main-card {
            background: white;
            border-radius: 24px;
            padding: clamp(20px, 6vw, 35px);
            box-shadow: 0 25px 50px -12px rgba(0,0,0,0.25);
            animation: fadeIn 0.6s ease;
        }
        
        @keyframes fadeIn {
            from { opacity: 0; transform: scale(0.96); }
            to { opacity: 1; transform: scale(1); }
        }
        
        /* Upload Area */
        .upload-area {
            border: 2px dashed #cbd5e1;
            border-radius: 20px;
            padding: clamp(35px, 8vw, 50px) clamp(20px, 5vw, 30px);
            text-align: center;
            cursor: pointer;
            transition: all 0.3s ease;
            background: #f8fafc;
        }
        
        .upload-area:hover {
            border-color: #667eea;
            background: #f1f5f9;
            transform: translateY(-2px);
        }
        
        .upload-area.drag-over {
            border-color: #10b981;
            background: #ecfdf5;
            transform: scale(1.01);
        }
        
        .upload-icon {
            font-size: clamp(2.5rem, 8vw, 3.5rem);
            margin-bottom: 15px;
            transition: transform 0.3s ease;
            display: inline-block;
        }
        
        .upload-area:hover .upload-icon {
            transform: scale(1.1);
        }
        
        .upload-area h3 {
            color: #1e293b;
            margin-bottom: 8px;
            font-size: clamp(1rem, 4vw, 1.2rem);
        }
        
        .upload-area p {
            color: #64748b;
            font-size: clamp(0.7rem, 3vw, 0.85rem);
        }
        
        #fileInput {
            display: none;
        }
        
        /* File Info Card */
        .file-info-card {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            border-radius: 20px;
            padding: 20px;
            color: white;
            animation: slideUp 0.5s ease;
        }
        
        @keyframes slideUp {
            from { opacity: 0; transform: translateY(30px); }
            to { opacity: 1; transform: translateY(0); }
        }
        
        .file-info-card .file-icon {
            font-size: 2.5rem;
            text-align: center;
            margin-bottom: 12px;
        }
        
        .file-info-card .file-name {
            font-size: 1rem;
            font-weight: 500;
            text-align: center;
            word-break: break-all;
            margin-bottom: 15px;
            opacity: 0.95;
        }
        
        .file-details-grid {
            display: flex;
            justify-content: center;
            gap: 20px;
            flex-wrap: wrap;
            margin-bottom: 15px;
        }
        
        .file-detail-item {
            background: rgba(255,255,255,0.15);
            border-radius: 12px;
            padding: 8px 16px;
            text-align: center;
            backdrop-filter: blur(10px);
        }
        
        .file-detail-item .label {
            font-size: 0.7rem;
            opacity: 0.8;
        }
        
        .file-detail-item .value {
            font-size: 0.9rem;
            font-weight: 600;
            margin-top: 4px;
        }
        
        .change-file-btn {
            background: rgba(255,255,255,0.25);
            border: none;
            color: white;
            padding: 8px 20px;
            border-radius: 30px;
            cursor: pointer;
            font-size: 0.8rem;
            transition: all 0.3s ease;
            width: 100%;
        }
        
        .change-file-btn:hover {
            background: rgba(255,255,255,0.4);
            transform: translateY(-2px);
        }
        
        /* Format Section */
        .format-section {
            margin-top: 25px;
        }
        
        .format-section label {
            display: block;
            font-weight: 600;
            margin-bottom: 10px;
            color: #1e293b;
            font-size: 0.9rem;
        }
        
        .format-select {
            width: 100%;
            padding: 12px 15px;
            border: 2px solid #e2e8f0;
            border-radius: 12px;
            font-size: 0.95rem;
            transition: all 0.3s ease;
            cursor: pointer;
            background: white;
        }
        
        .format-select:hover {
            border-color: #667eea;
        }
        
        .format-select:focus {
            outline: none;
            border-color: #667eea;
            box-shadow: 0 0 0 3px rgba(102,126,234,0.2);
        }
        
        .format-info {
            margin-top: 8px;
            font-size: 0.75rem;
            color: #64748b;
        }
        
        /* Convert Button */
        .convert-btn {
            width: 100%;
            margin-top: 25px;
            padding: 14px;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            border: none;
            border-radius: 12px;
            font-size: 1rem;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.3s ease;
        }
        
        .convert-btn:hover:not(:disabled) {
            transform: translateY(-2px);
            box-shadow: 0 10px 25px -5px rgba(102,126,234,0.4);
        }
        
        .convert-btn:disabled {
            opacity: 0.5;
            cursor: not-allowed;
        }
        
        /* Conversion Animation Section */
        .conversion-section {
            margin-top: 25px;
            display: none;
            animation: fadeIn 0.4s ease;
        }
        
        .progress-container {
            margin: 20px 0;
        }
        
        .progress-bar {
            width: 100%;
            height: 10px;
            background: #e2e8f0;
            border-radius: 20px;
            overflow: hidden;
        }
        
        .progress-fill {
            width: 0%;
            height: 100%;
            background: linear-gradient(90deg, #667eea, #764ba2);
            transition: width 0.3s cubic-bezier(0.4, 0, 0.2, 1);
            border-radius: 20px;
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
            color: #475569;
            font-size: 0.85rem;
            margin-top: 10px;
            text-align: center;
        }
        
        .spinner-container {
            margin: 20px auto;
            position: relative;
            width: 50px;
            height: 50px;
        }
        
        .spinner {
            position: absolute;
            width: 100%;
            height: 100%;
            border: 3px solid #e2e8f0;
            border-top: 3px solid #667eea;
            border-radius: 50%;
            animation: spin 1s linear infinite;
        }
        
        .spinner-inner {
            position: absolute;
            top: 12px;
            left: 12px;
            width: 26px;
            height: 26px;
            border: 2px solid #e2e8f0;
            border-bottom: 2px solid #764ba2;
            border-radius: 50%;
            animation: spinReverse 0.6s linear infinite;
        }
        
        @keyframes spin {
            0% { transform: rotate(0deg); }
            100% { transform: rotate(360deg); }
        }
        
        @keyframes spinReverse {
            0% { transform: rotate(0deg); }
            100% { transform: rotate(-360deg); }
        }
        
        .conversion-message {
            text-align: center;
            margin-top: 15px;
            color: #667eea;
            font-size: 0.85rem;
        }
        
        .time-elapsed {
            font-size: 0.75rem;
            color: #94a3b8;
            margin-top: 10px;
            text-align: center;
            font-family: monospace;
        }
        
        /* Success Section */
        .success-message {
            background: linear-gradient(135deg, #f0fdf4 0%, #dcfce7 100%);
            border-radius: 16px;
            padding: 20px;
            text-align: center;
            margin-top: 20px;
            display: none;
            animation: bounceIn 0.5s ease;
            border: 1px solid #bbf7d0;
        }
        
        @keyframes bounceIn {
            0% { opacity: 0; transform: scale(0.9); }
            50% { opacity: 1; transform: scale(1.02); }
            100% { opacity: 1; transform: scale(1); }
        }
        
        .success-message p {
            color: #166534;
            font-weight: 600;
            margin-bottom: 15px;
        }
        
        .btn-download {
            background: linear-gradient(135deg, #22c55e 0%, #16a34a 100%);
            color: white;
            border: none;
            padding: 12px 28px;
            border-radius: 40px;
            font-size: 0.9rem;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.3s ease;
        }
        
        .btn-download:hover {
            transform: translateY(-2px);
            box-shadow: 0 10px 20px -5px rgba(34,197,94,0.4);
        }
        
        .btn-reset {
            margin-top: 12px;
            background: #e2e8f0;
            color: #1e293b;
            border: none;
            padding: 10px 24px;
            border-radius: 40px;
            font-size: 0.85rem;
            font-weight: 500;
            cursor: pointer;
            transition: all 0.3s ease;
        }
        
        .btn-reset:hover {
            background: #cbd5e1;
            transform: translateY(-2px);
        }
        
        /* Supported Formats */
        .supported-formats {
            margin-top: 25px;
            padding-top: 20px;
            border-top: 1px solid #e2e8f0;
        }
        
        .supported-formats h4 {
            color: #1e293b;
            margin-bottom: 12px;
            font-size: 0.85rem;
        }
        
        .format-badges {
            display: flex;
            flex-wrap: wrap;
            justify-content: center;
            gap: 8px;
        }
        
        .badge {
            padding: 4px 12px;
            background: #f1f5f9;
            border-radius: 30px;
            font-size: 0.7rem;
            color: #475569;
            transition: all 0.3s ease;
            cursor: pointer;
        }
        
        .badge:hover {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            transform: translateY(-2px);
        }
        
        /* Toast Message */
        .toast-message {
            position: fixed;
            bottom: 30px;
            right: 30px;
            background: #1e293b;
            color: white;
            padding: 12px 24px;
            border-radius: 50px;
            box-shadow: 0 10px 25px -5px rgba(0,0,0,0.2);
            z-index: 1000;
            animation: slideInUp 0.3s ease, fadeOut 0.3s ease 2.7s forwards;
            font-size: 0.85rem;
        }
        
        @keyframes slideInUp {
            from { transform: translateY(100%); opacity: 0; }
            to { transform: translateY(0); opacity: 1; }
        }
        
        @keyframes fadeOut {
            to { opacity: 0; visibility: hidden; }
        }
        
        /* Error Message */
        .error-message {
            background: #fef2f2;
            color: #dc2626;
            padding: 12px;
            border-radius: 12px;
            margin-top: 15px;
            display: none;
            font-size: 0.85rem;
            text-align: center;
            border: 1px solid #fecaca;
        }
        
        .error-message.show {
            display: block;
            animation: shake 0.4s ease;
        }
        
        @keyframes shake {
            0%, 100% { transform: translateX(0); }
            25% { transform: translateX(-5px); }
            75% { transform: translateX(5px); }
        }
        
        /* Loading Overlay */
        .loading-overlay {
            position: fixed;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            background: rgba(0,0,0,0.8);
            display: none;
            justify-content: center;
            align-items: center;
            z-index: 2000;
            backdrop-filter: blur(4px);
        }
        
        .loading-overlay.show {
            display: flex;
            animation: fadeInOverlay 0.2s ease;
        }
        
        @keyframes fadeInOverlay {
            from { opacity: 0; }
            to { opacity: 1; }
        }
        
        .loading-content {
            background: white;
            border-radius: 24px;
            padding: 35px;
            text-align: center;
            min-width: 250px;
        }
        
        .loading-spinner {
            width: 50px;
            height: 50px;
            margin: 0 auto 20px;
            position: relative;
        }
        
        .loading-spinner::before {
            content: '';
            position: absolute;
            width: 100%;
            height: 100%;
            border-radius: 50%;
            border: 3px solid #e2e8f0;
            border-top: 3px solid #667eea;
            animation: spin 1s linear infinite;
        }
        
        .loading-content p {
            color: #1e293b;
            font-size: 0.9rem;
        }
        
        /* Footer */
        .footer-note {
            text-align: center;
            margin-top: 20px;
            color: rgba(255,255,255,0.6);
            font-size: 0.7rem;
        }
        
        @media (max-width: 480px) {
            .container { padding: 15px; }
            .file-details-grid { gap: 12px; }
            .file-detail-item { padding: 6px 12px; }
            .toast-message { bottom: 20px; right: 20px; left: 20px; text-align: center; }
        }
    </style>
</head>
<body>
    <jsp:include page="header.jsp" />
    
    <div class="container">
        <div class="header">
            <h1>🎥 Video Converter</h1>
            <p>Convert any video format — fast, free, and secure</p>
        </div>
        
        <div class="main-card">
            <form id="uploadForm" action="${pageContext.request.contextPath}/upload" method="post" enctype="multipart/form-data">
                <!-- Upload Area -->
                <div id="uploadArea" class="upload-area">
                    <div class="upload-icon">📁</div>
                    <h3>Click or drag & drop to upload</h3>
                    <p>MP4, MOV, AVI, MKV, WEBM, FLV, 3GP, MPG (Max 500MB)</p>
                    <input type="file" name="videoFile" id="fileInput" accept="video/*">
                </div>
                
                <!-- File Info Card -->
                <div id="fileInfoCard" style="display: none;">
                    <div class="file-info-card">
                        <div class="file-icon">🎬</div>
                        <div class="file-name" id="displayFileName"></div>
                        <div class="file-details-grid">
                            <div class="file-detail-item">
                                <div class="label">Size</div>
                                <div class="value" id="displayFileSize"></div>
                            </div>
                            <div class="file-detail-item">
                                <div class="label">Format</div>
                                <div class="value" id="displayFileFormat"></div>
                            </div>
                        </div>
                        <button type="button" class="change-file-btn" onclick="resetFile()">📁 Change file</button>
                    </div>
                </div>
                
                <div class="format-section">
                    <label>🎯 Convert to</label>
                    <select name="targetFormat" id="targetFormat" class="format-select" required>
                        <option value="">Select format...</option>
                        <option value="mp4">MP4 — Most compatible</option>
                        <option value="mov">MOV — Apple QuickTime</option>
                        <option value="avi">AVI — Windows legacy</option>
                        <option value="mkv">MKV — High quality</option>
                        <option value="webm">WEBM — Web optimized</option>
                        <option value="gif">GIF — Animated image</option>
                        <option value="flv">FLV — Flash video</option>
                        <option value="3gp">3GP — Mobile devices</option>
                        <option value="mpg">MPG — MPEG format</option>
                    </select>
                    <div class="format-info" id="formatInfo"></div>
                </div>
                
                <button type="submit" class="convert-btn" id="convertBtn" disabled>Convert video</button>
            </form>
            
            <!-- Conversion Animation Section -->
            <div id="conversionSection" class="conversion-section">
                <div class="spinner-container">
                    <div class="spinner"></div>
                    <div class="spinner-inner"></div>
                </div>
                <div class="progress-container">
                    <div class="progress-bar">
                        <div class="progress-fill" id="progressFill">0%</div>
                    </div>
                    <div class="progress-text" id="progressText">Starting conversion...</div>
                    <div class="time-elapsed" id="timeElapsed">Elapsed: 0s</div>
                </div>
                <div class="conversion-message">
                    ⏳ Processing your video
                </div>
            </div>
            
            <!-- Success Section -->
            <div id="successSection" class="success-message">
                <p>✅ Conversion completed successfully!</p>
                <button onclick="downloadFile()" class="btn-download">⬇️ Download converted video</button>
                <div>
                    <button onclick="resetAll()" class="btn-reset">🔄 Convert another video</button>
                </div>
            </div>
            
            <div class="supported-formats">
                <h4>📋 Supported formats</h4>
                <div class="format-badges">
                    <span class="badge" onclick="selectFormat('mp4')">MP4</span>
                    <span class="badge" onclick="selectFormat('mov')">MOV</span>
                    <span class="badge" onclick="selectFormat('avi')">AVI</span>
                    <span class="badge" onclick="selectFormat('mkv')">MKV</span>
                    <span class="badge" onclick="selectFormat('webm')">WEBM</span>
                    <span class="badge" onclick="selectFormat('gif')">GIF</span>
                    <span class="badge" onclick="selectFormat('flv')">FLV</span>
                    <span class="badge" onclick="selectFormat('3gp')">3GP</span>
                    <span class="badge" onclick="selectFormat('mpg')">MPG</span>
                </div>
            </div>
            
            <div class="error-message" id="errorMessage"></div>
        </div>
        <div class="footer-note">
            🔒 Files are automatically deleted after 1 hour • No registration required
        </div>
    </div>
    
    <!-- Loading Overlay -->
    <div id="loadingOverlay" class="loading-overlay">
        <div class="loading-content">
            <div class="loading-spinner"></div>
            <p>Uploading your video...</p>
        </div>
    </div>
    
    <jsp:include page="footer.jsp" />
    
    <script>
        // DOM Elements
        const uploadArea = document.getElementById('uploadArea');
        const fileInput = document.getElementById('fileInput');
        const fileInfoCard = document.getElementById('fileInfoCard');
        const displayFileName = document.getElementById('displayFileName');
        const displayFileSize = document.getElementById('displayFileSize');
        const displayFileFormat = document.getElementById('displayFileFormat');
        const convertBtn = document.getElementById('convertBtn');
        const targetFormat = document.getElementById('targetFormat');
        const formatInfo = document.getElementById('formatInfo');
        const form = document.getElementById('uploadForm');
        const loadingOverlay = document.getElementById('loadingOverlay');
        const errorMessage = document.getElementById('errorMessage');
        const conversionSection = document.getElementById('conversionSection');
        const successSection = document.getElementById('successSection');
        const progressFill = document.getElementById('progressFill');
        const progressText = document.getElementById('progressText');
        const timeElapsed = document.getElementById('timeElapsed');
        
        let selectedFile = null;
        let startTime = null;
        let elapsedInterval = null;
        let progressInterval = null;
        
        const formatDescriptions = {
            'mp4': 'MPEG-4 — Best compatibility across all devices',
            'mov': 'QuickTime — Native Apple format',
            'avi': 'Audio Video Interleave — Legacy Windows format',
            'mkv': 'Matroska — Supports multiple audio/subtitle tracks',
            'webm': 'WebM — Optimized for web streaming',
            'gif': 'GIF — Animated image (lower quality)',
            'flv': 'Flash Video — Legacy web format',
            '3gp': '3GPP — For mobile devices',
            'mpg': 'MPEG — Standard for video CDs'
        };
        
        function selectFormat(format) {
            targetFormat.value = format;
            const event = new Event('change');
            targetFormat.dispatchEvent(event);
            document.querySelector('.format-section').scrollIntoView({ behavior: 'smooth', block: 'center' });
        }
        
        function showToast(message) {
            const toast = document.createElement('div');
            toast.className = 'toast-message';
            toast.textContent = message;
            document.body.appendChild(toast);
            setTimeout(() => toast.remove(), 3000);
        }
        
        targetFormat.addEventListener('change', function() {
            const format = this.value;
            if (format && formatDescriptions[format]) {
                formatInfo.textContent = formatDescriptions[format];
                formatInfo.style.color = '#667eea';
            } else {
                formatInfo.textContent = '';
            }
            checkFormValidity();
        });
        
        uploadArea.addEventListener('click', () => fileInput.click());
        
        uploadArea.addEventListener('dragover', (e) => {
            e.preventDefault();
            uploadArea.classList.add('drag-over');
        });
        
        uploadArea.addEventListener('dragleave', () => {
            uploadArea.classList.remove('drag-over');
        });
        
        uploadArea.addEventListener('drop', (e) => {
            e.preventDefault();
            uploadArea.classList.remove('drag-over');
            const files = e.dataTransfer.files;
            if (files.length > 0) handleFileSelect(files[0]);
        });
        
        fileInput.addEventListener('change', (e) => {
            if (e.target.files.length > 0) handleFileSelect(e.target.files[0]);
        });
        
        function handleFileSelect(file) {
            const maxSize = 500 * 1024 * 1024;
            
            if (file.size > maxSize) {
                showError('File too large. Maximum size is 500MB.');
                return;
            }
            
            selectedFile = file;
            
            displayFileName.textContent = file.name.length > 50 ? file.name.substring(0, 47) + '...' : file.name;
            displayFileSize.textContent = formatFileSize(file.size);
            displayFileFormat.textContent = file.name.split('.').pop().toUpperCase();
            
            uploadArea.style.opacity = '0';
            setTimeout(() => {
                uploadArea.style.display = 'none';
                fileInfoCard.style.display = 'block';
                fileInfoCard.style.opacity = '0';
                fileInfoCard.style.transform = 'translateY(20px)';
                setTimeout(() => {
                    fileInfoCard.style.opacity = '1';
                    fileInfoCard.style.transform = 'translateY(0)';
                }, 50);
            }, 200);
            
            hideError();
            checkFormValidity();
            showToast('✓ Video loaded successfully');
        }
        
        function resetFile() {
            selectedFile = null;
            fileInput.value = '';
            
            fileInfoCard.style.opacity = '0';
            fileInfoCard.style.transform = 'translateY(20px)';
            setTimeout(() => {
                fileInfoCard.style.display = 'none';
                uploadArea.style.display = 'block';
                uploadArea.style.opacity = '0';
                setTimeout(() => {
                    uploadArea.style.opacity = '1';
                }, 50);
            }, 200);
            
            convertBtn.disabled = true;
            targetFormat.value = '';
            formatInfo.textContent = '';
            showToast('✓ File selection cleared');
        }
        
        function resetAll() {
            // Clear intervals
            if (progressInterval) clearInterval(progressInterval);
            if (elapsedInterval) clearInterval(elapsedInterval);
            
            // Reset UI
            conversionSection.style.display = 'none';
            successSection.style.display = 'none';
            uploadArea.style.display = 'block';
            fileInfoCard.style.display = 'none';
            convertBtn.disabled = true;
            targetFormat.value = '';
            formatInfo.textContent = '';
            selectedFile = null;
            fileInput.value = '';
            progressFill.style.width = '0%';
            progressFill.textContent = '0%';
            
            // Clear session via AJAX
            fetch('${pageContext.request.contextPath}/clear', { method: 'POST' }).catch(() => {});
            
            showToast('✓ Ready for new conversion');
        }
        
        function formatFileSize(bytes) {
            if (bytes < 1024) return bytes + ' B';
            if (bytes < 1024 * 1024) return (bytes / 1024).toFixed(1) + ' KB';
            if (bytes < 1024 * 1024 * 1024) return (bytes / (1024 * 1024)).toFixed(1) + ' MB';
            return (bytes / (1024 * 1024 * 1024)).toFixed(1) + ' GB';
        }
        
        function checkFormValidity() {
            convertBtn.disabled = !(selectedFile && targetFormat.value);
        }
        
        function showError(message) {
            errorMessage.textContent = message;
            errorMessage.classList.add('show');
            setTimeout(() => errorMessage.classList.remove('show'), 5000);
        }
        
        function hideError() {
            errorMessage.classList.remove('show');
        }
        
        function updateElapsedTime() {
            if (!startTime) return;
            const elapsed = Math.floor((Date.now() - startTime) / 1000);
            const minutes = Math.floor(elapsed / 60);
            const seconds = elapsed % 60;
            if (minutes > 0) {
                timeElapsed.textContent = `Elapsed: ${minutes}m ${seconds}s`;
            } else {
                timeElapsed.textContent = `Elapsed: ${seconds}s`;
            }
        }
        
        function startConversion() {
            conversionSection.style.display = 'block';
            successSection.style.display = 'none';
            startTime = Date.now();
            elapsedInterval = setInterval(updateElapsedTime, 1000);
            
            // Animated progress
            let progress = 0;
            progressInterval = setInterval(() => {
                if (progress < 90) {
                    progress += Math.random() * 5;
                    if (progress > 90) progress = 90;
                    progressFill.style.width = progress + '%';
                    progressFill.textContent = Math.floor(progress) + '%';
                    
                    if (progress < 25) progressText.textContent = 'Analyzing video file...';
                    else if (progress < 50) progressText.textContent = 'Converting video format...';
                    else if (progress < 75) progressText.textContent = 'Optimizing output quality...';
                    else progressText.textContent = 'Finalizing conversion...';
                }
            }, 800);
            
            // Long-polling request
            fetch('${pageContext.request.contextPath}/convert', {
                cache: 'no-store',
                headers: { 'Cache-Control': 'no-cache' }
            })
            .then(res => res.json())
            .then(data => {
                clearInterval(progressInterval);
                progressFill.style.width = '100%';
                progressFill.textContent = '100%';
                progressText.textContent = 'Conversion completed!';
                
                if (data.success === true) {
                    conversionSection.style.display = 'none';
                    successSection.style.display = 'block';
                    if (elapsedInterval) clearInterval(elapsedInterval);
                    showToast('✓ Conversion completed successfully');
                } else {
                    showError('Conversion failed. Please try again.');
                    resetAll();
                }
            })
            .catch(err => {
                clearInterval(progressInterval);
                console.error('Conversion error:', err);
                showError('Conversion failed. Please try again.');
                resetAll();
            });
        }
        
        function downloadFile() {
            window.location.href = '${pageContext.request.contextPath}/download';
        }
        
        form.addEventListener('submit', function(e) {
            if (!selectedFile || !targetFormat.value) {
                e.preventDefault();
                showError('Please select a file and target format');
                return;
            }
            
            loadingOverlay.classList.add('show');
            
            setTimeout(() => {
                loadingOverlay.classList.remove('show');
                startConversion();
            }, 500);
        });
    </script>
</body>
</html>