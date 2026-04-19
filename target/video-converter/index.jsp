<!DOCTYPE html>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    // Clear any previous session attributes for fresh start
    session.removeAttribute("uploadSuccess");
    session.removeAttribute("conversionStatus");
    session.removeAttribute("conversionError");
    session.removeAttribute("conversionProgress");
%>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0, user-scalable=yes">
    <title>Video Converter - Convert Any Video Format</title>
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
            max-width: 1200px;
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
            font-size: clamp(1.8rem, 5vw, 3rem);
            margin-bottom: 10px;
            animation: fadeInDown 0.6s ease;
        }
        
        .header p {
            font-size: clamp(0.9rem, 4vw, 1.2rem);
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
            border-radius: 20px;
            padding: clamp(20px, 5vw, 40px);
            box-shadow: 0 20px 60px rgba(0,0,0,0.3);
            animation: fadeIn 0.6s ease;
        }
        
        @keyframes fadeIn {
            from { opacity: 0; transform: scale(0.95); }
            to { opacity: 1; transform: scale(1); }
        }
        
        /* Upload Area */
        .upload-area {
            border: 3px dashed #667eea;
            border-radius: 15px;
            padding: clamp(40px, 8vw, 60px) clamp(20px, 5vw, 40px);
            text-align: center;
            cursor: pointer;
            transition: all 0.3s ease;
            background: #f8f9ff;
        }
        
        .upload-area:hover {
            border-color: #764ba2;
            background: #f0f2ff;
            transform: translateY(-2px);
        }
        
        .upload-area.drag-over {
            border-color: #00d4ff;
            background: #e8f0fe;
        }
        
        .upload-icon {
            font-size: clamp(2.5rem, 8vw, 4rem);
            margin-bottom: 15px;
        }
        
        .upload-area h3 {
            color: #667eea;
            margin-bottom: 10px;
            font-size: clamp(1rem, 4vw, 1.3rem);
        }
        
        .upload-area p {
            color: #999;
            font-size: clamp(0.75rem, 3vw, 0.9rem);
        }
        
        #fileInput {
            display: none;
        }
        
        /* File Info Card (replaces upload area after selection) */
        .file-info-card {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            border-radius: 15px;
            padding: 25px;
            color: white;
            animation: slideUp 0.5s ease;
        }
        
        @keyframes slideUp {
            from { opacity: 0; transform: translateY(20px); }
            to { opacity: 1; transform: translateY(0); }
        }
        
        .file-info-card .file-icon {
            font-size: 3rem;
            text-align: center;
            margin-bottom: 15px;
        }
        
        .file-info-card .file-name {
            font-size: 1.1rem;
            font-weight: 600;
            text-align: center;
            word-break: break-all;
            margin-bottom: 15px;
        }
        
        .file-details-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(150px, 1fr));
            gap: 15px;
            margin-top: 15px;
        }
        
        .file-detail-item {
            background: rgba(255,255,255,0.2);
            border-radius: 10px;
            padding: 10px;
            text-align: center;
        }
        
        .file-detail-item .label {
            font-size: 0.75rem;
            opacity: 0.8;
        }
        
        .file-detail-item .value {
            font-size: 1rem;
            font-weight: 600;
            margin-top: 5px;
        }
        
        .change-file-btn {
            background: rgba(255,255,255,0.3);
            border: none;
            color: white;
            padding: 8px 20px;
            border-radius: 20px;
            cursor: pointer;
            margin-top: 15px;
            font-size: 0.85rem;
            transition: all 0.3s ease;
            width: 100%;
        }
        
        .change-file-btn:hover {
            background: rgba(255,255,255,0.5);
        }
        
        /* Format Section */
        .format-section {
            margin-top: 25px;
        }
        
        .format-section label {
            display: block;
            font-weight: 600;
            margin-bottom: 10px;
            color: #667eea;
        }
        
        .format-select {
            width: 100%;
            padding: 12px 15px;
            border: 2px solid #e0e0e0;
            border-radius: 10px;
            font-size: 1rem;
            transition: all 0.3s ease;
            cursor: pointer;
        }
        
        .format-select:focus {
            outline: none;
            border-color: #667eea;
        }
        
        .format-info {
            margin-top: 8px;
            font-size: 0.8rem;
            color: #999;
        }
        
        /* Convert Button */
        .convert-btn {
            width: 100%;
            margin-top: 25px;
            padding: 14px;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            border: none;
            border-radius: 10px;
            font-size: 1.1rem;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.3s ease;
        }
        
        .convert-btn:hover:not(:disabled) {
            transform: translateY(-2px);
            box-shadow: 0 10px 20px rgba(102,126,234,0.3);
        }
        
        .convert-btn:disabled {
            opacity: 0.6;
            cursor: not-allowed;
        }
        
        /* Success Toast Message */
        .toast-message {
            position: fixed;
            top: 20px;
            right: 20px;
            background: #4caf50;
            color: white;
            padding: 12px 24px;
            border-radius: 10px;
            box-shadow: 0 4px 12px rgba(0,0,0,0.2);
            z-index: 1000;
            animation: slideInRight 0.3s ease, fadeOut 0.5s ease 2.5s forwards;
            font-size: 0.9rem;
        }
        
        @keyframes slideInRight {
            from { transform: translateX(100%); opacity: 0; }
            to { transform: translateX(0); opacity: 1; }
        }
        
        @keyframes fadeOut {
            to { opacity: 0; visibility: hidden; }
        }
        
        /* Supported Formats */
        .supported-formats {
            margin-top: 25px;
            padding-top: 20px;
            border-top: 1px solid #e0e0e0;
        }
        
        .supported-formats h4 {
            color: #667eea;
            margin-bottom: 12px;
            font-size: 0.95rem;
        }
        
        .format-badges {
            display: flex;
            flex-wrap: wrap;
            gap: 8px;
        }
        
        .badge {
            padding: 4px 10px;
            background: #f0f0f0;
            border-radius: 20px;
            font-size: 0.75rem;
            color: #666;
        }
        
        /* Loading Overlay */
        .loading-overlay {
            position: fixed;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            background: rgba(0,0,0,0.7);
            display: none;
            justify-content: center;
            align-items: center;
            z-index: 2000;
        }
        
        .loading-overlay.show {
            display: flex;
        }
        
        .loading-content {
            background: white;
            border-radius: 20px;
            padding: 30px;
            text-align: center;
            animation: pulse 1s infinite;
        }
        
        .loading-spinner {
            border: 4px solid #f3f3f3;
            border-top: 4px solid #667eea;
            border-radius: 50%;
            width: 50px;
            height: 50px;
            animation: spin 1s linear infinite;
            margin: 0 auto 15px;
        }
        
        .error-message {
            background: #fee;
            color: #c33;
            padding: 10px;
            border-radius: 8px;
            margin-top: 15px;
            display: none;
        }
        
        .error-message.show {
            display: block;
        }
        
        @media (max-width: 480px) {
            .container { padding: 15px; }
            .file-details-grid { grid-template-columns: 1fr; }
        }
    </style>
</head>
<body>
    <jsp:include page="header.jsp" />
    
    <div class="container">
        <div class="header">
            <h1>🎥 Video Converter</h1>
            <p>Convert any video format - Fast, Free, and Secure</p>
        </div>
        
        <div class="main-card">
            <form id="uploadForm" action="${pageContext.request.contextPath}/upload" method="post" enctype="multipart/form-data">
                <!-- Upload Area (hidden after file selection) -->
                <div id="uploadArea" class="upload-area">
                    <div class="upload-icon">📁</div>
                    <h3>Click or Drag & Drop to Upload</h3>
                    <p>MP4, MOV, AVI, MKV, WEBM, FLV, 3GP, MPG (Max 500MB)</p>
                    <input type="file" name="videoFile" id="fileInput" accept="video/*">
                </div>
                
                <!-- File Info Card (shown after selection) -->
                <div id="fileInfoCard" style="display: none;">
                    <div class="file-info-card">
                        <div class="file-icon">🎬</div>
                        <div class="file-name" id="displayFileName"></div>
                        <div class="file-details-grid">
                            <div class="file-detail-item">
                                <div class="label">File Size</div>
                                <div class="value" id="displayFileSize"></div>
                            </div>
                            <div class="file-detail-item">
                                <div class="label">Format</div>
                                <div class="value" id="displayFileFormat"></div>
                            </div>
                        </div>
                        <button type="button" class="change-file-btn" onclick="resetFile()">📁 Change File</button>
                    </div>
                </div>
                
                <div class="format-section">
                    <label>🎯 Convert to:</label>
                    <select name="targetFormat" id="targetFormat" class="format-select" required>
                        <option value="">Select output format...</option>
                        <option value="mp4">MP4 - Most Compatible</option>
                        <option value="mov">MOV - Apple QuickTime</option>
                        <option value="avi">AVI - Windows Legacy</option>
                        <option value="mkv">MKV - High Quality</option>
                        <option value="webm">WEBM - Web Optimized</option>
                        <option value="gif">GIF - Animated Image</option>
                        <option value="flv">FLV - Flash Video</option>
                        <option value="3gp">3GP - Mobile Devices</option>
                        <option value="mpg">MPG - MPEG Format</option>
                    </select>
                    <div class="format-info" id="formatInfo"></div>
                </div>
                
                <button type="submit" class="convert-btn" id="convertBtn" disabled>Convert Video</button>
            </form>
            
            <div class="supported-formats">
                <h4>📋 Supported Formats</h4>
                <div class="format-badges">
                    <span class="badge">MP4</span> <span class="badge">MOV</span> <span class="badge">AVI</span>
                    <span class="badge">MKV</span> <span class="badge">WEBM</span> <span class="badge">GIF</span>
                    <span class="badge">FLV</span> <span class="badge">3GP</span> <span class="badge">MPG</span>
                </div>
            </div>
            
            <div class="error-message" id="errorMessage"></div>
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
        
        let selectedFile = null;
        
        const formatDescriptions = {
            'mp4': 'MPEG-4 - Best compatibility across all devices',
            'mov': 'QuickTime - Native Apple format',
            'avi': 'Audio Video Interleave - Legacy Windows format',
            'mkv': 'Matroska - Supports multiple audio/subtitle tracks',
            'webm': 'WebM - Optimized for web streaming',
            'gif': 'GIF - Animated image (lower quality)',
            'flv': 'Flash Video - Legacy web format',
            '3gp': '3GPP - For mobile devices',
            'mpg': 'MPEG - Standard for video CDs'
        };
        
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
            
            // Update display
            displayFileName.textContent = file.name;
            displayFileSize.textContent = formatFileSize(file.size);
            displayFileFormat.textContent = file.name.split('.').pop().toUpperCase();
            
            // Hide upload area, show file card
            uploadArea.style.display = 'none';
            fileInfoCard.style.display = 'block';
            
            hideError();
            checkFormValidity();
            showToast('✓ Video loaded successfully!');
        }
        
        function resetFile() {
            selectedFile = null;
            fileInput.value = '';
            uploadArea.style.display = 'block';
            fileInfoCard.style.display = 'none';
            convertBtn.disabled = true;
            targetFormat.value = '';
            formatInfo.textContent = '';
        }
        
        function formatFileSize(bytes) {
            if (bytes < 1024) return bytes + ' B';
            if (bytes < 1024 * 1024) return (bytes / 1024).toFixed(2) + ' KB';
            if (bytes < 1024 * 1024 * 1024) return (bytes / (1024 * 1024)).toFixed(2) + ' MB';
            return (bytes / (1024 * 1024 * 1024)).toFixed(2) + ' GB';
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
        
        form.addEventListener('submit', function(e) {
            if (!selectedFile || !targetFormat.value) {
                e.preventDefault();
                showError('Please select a file and target format');
                return;
            }
            loadingOverlay.classList.add('show');
        });
    </script>
</body>
</html>