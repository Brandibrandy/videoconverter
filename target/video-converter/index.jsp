<!DOCTYPE html>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>
<%
    // Clear any previous session attributes for fresh start
    session.removeAttribute("uploadSuccess");
    session.removeAttribute("conversionStatus");
    session.removeAttribute("conversionError");
%>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Video Converter - Convert Any Video Format</title>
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
            color: #333;
        }
        
        .container {
            max-width: 1200px;
            margin: 0 auto;
            padding: 20px;
        }
        
        .header {
            text-align: center;
            padding: 40px 20px;
            color: white;
        }
        
        .header h1 {
            font-size: 3rem;
            margin-bottom: 10px;
            animation: fadeInDown 0.8s ease;
        }
        
        .header p {
            font-size: 1.2rem;
            opacity: 0.9;
            animation: fadeInUp 0.8s ease;
        }
        
        @keyframes fadeInDown {
            from {
                opacity: 0;
                transform: translateY(-30px);
            }
            to {
                opacity: 1;
                transform: translateY(0);
            }
        }
        
        @keyframes fadeInUp {
            from {
                opacity: 0;
                transform: translateY(30px);
            }
            to {
                opacity: 1;
                transform: translateY(0);
            }
        }
        
        .main-card {
            background: white;
            border-radius: 20px;
            padding: 40px;
            box-shadow: 0 20px 60px rgba(0,0,0,0.3);
            animation: fadeIn 1s ease;
        }
        
        @keyframes fadeIn {
            from {
                opacity: 0;
                transform: scale(0.95);
            }
            to {
                opacity: 1;
                transform: scale(1);
            }
        }
        
        .upload-area {
            border: 3px dashed #667eea;
            border-radius: 15px;
            padding: 60px 40px;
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
            font-size: 4rem;
            margin-bottom: 20px;
        }
        
        .upload-area h3 {
            color: #667eea;
            margin-bottom: 10px;
        }
        
        .upload-area p {
            color: #999;
            font-size: 0.9rem;
        }
        
        #fileInput {
            display: none;
        }
        
        .file-info {
            margin-top: 20px;
            padding: 15px;
            background: #e8f0fe;
            border-radius: 10px;
            display: none;
        }
        
        .file-info.show {
            display: block;
            animation: slideIn 0.5s ease;
        }
        
        @keyframes slideIn {
            from {
                opacity: 0;
                transform: translateY(-10px);
            }
            to {
                opacity: 1;
                transform: translateY(0);
            }
        }
        
        .format-section {
            margin-top: 30px;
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
            margin-top: 10px;
            font-size: 0.85rem;
            color: #999;
        }
        
        .convert-btn {
            width: 100%;
            margin-top: 30px;
            padding: 15px;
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
        
        .supported-formats {
            margin-top: 30px;
            padding-top: 20px;
            border-top: 1px solid #e0e0e0;
        }
        
        .supported-formats h4 {
            color: #667eea;
            margin-bottom: 15px;
        }
        
        .format-badges {
            display: flex;
            flex-wrap: wrap;
            gap: 10px;
        }
        
        .badge {
            padding: 5px 12px;
            background: #f0f0f0;
            border-radius: 20px;
            font-size: 0.85rem;
            color: #666;
        }
        
        .badge:hover {
            background: #667eea;
            color: white;
            cursor: pointer;
        }
        
        .loading {
            display: none;
            text-align: center;
            margin-top: 20px;
        }
        
        .loading.show {
            display: block;
        }
        
        .spinner {
            border: 3px solid #f3f3f3;
            border-top: 3px solid #667eea;
            border-radius: 50%;
            width: 40px;
            height: 40px;
            animation: spin 1s linear infinite;
            margin: 0 auto 10px;
        }
        
        @keyframes spin {
            0% { transform: rotate(0deg); }
            100% { transform: rotate(360deg); }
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
            animation: shake 0.5s ease;
        }
        
        @keyframes shake {
            0%, 100% { transform: translateX(0); }
            25% { transform: translateX(-10px); }
            75% { transform: translateX(10px); }
        }
        
        @media (max-width: 768px) {
            .header h1 {
                font-size: 2rem;
            }
            
            .main-card {
                padding: 20px;
            }
            
            .upload-area {
                padding: 40px 20px;
            }
        }
    </style>
</head>
<body>
    <jsp:include page="header.jsp" />
    
    <div class="container">
        <div class="header">
            <h1>🎥 Video Converter</h1>
            <p>Convert any video format to any other format - Fast, Free, and Secure</p>
        </div>
        
        <div class="main-card">
            <form id="uploadForm" action="${pageContext.request.contextPath}/upload" method="post" enctype="multipart/form-data">
                <div class="upload-area" id="uploadArea">
                    <div class="upload-icon">📁</div>
                    <h3>Click or Drag & Drop to Upload</h3>
                    <p>Supported formats: MP4, MOV, AVI, MKV, WEBM, FLV, 3GP, MPG (Max 500MB)</p>
                    <input type="file" name="videoFile" id="fileInput" accept="video/*">
                </div>
                
                <div class="file-info" id="fileInfo">
                    <strong>Selected file:</strong> <span id="fileName"></span><br>
                    <strong>Size:</strong> <span id="fileSize"></span><br>
                    <strong>Format:</strong> <span id="fileFormat"></span>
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
            
            <div class="loading" id="loading">
                <div class="spinner"></div>
                <p>Uploading and converting... Please wait</p>
            </div>
            
            <div class="error-message" id="errorMessage"></div>
            
            <div class="supported-formats">
                <h4>📋 Supported Conversions</h4>
                <div class="format-badges">
                    <span class="badge">MP4</span>
                    <span class="badge">MOV</span>
                    <span class="badge">AVI</span>
                    <span class="badge">MKV</span>
                    <span class="badge">WEBM</span>
                    <span class="badge">GIF</span>
                    <span class="badge">FLV</span>
                    <span class="badge">3GP</span>
                    <span class="badge">MPG</span>
                </div>
            </div>
        </div>
    </div>
    
    <jsp:include page="footer.jsp" />
    
    <script>
        const uploadArea = document.getElementById('uploadArea');
        const fileInput = document.getElementById('fileInput');
        const fileInfo = document.getElementById('fileInfo');
        const fileName = document.getElementById('fileName');
        const fileSize = document.getElementById('fileSize');
        const fileFormat = document.getElementById('fileFormat');
        const convertBtn = document.getElementById('convertBtn');
        const targetFormat = document.getElementById('targetFormat');
        const formatInfo = document.getElementById('formatInfo');
        const form = document.getElementById('uploadForm');
        const loading = document.getElementById('loading');
        const errorMessage = document.getElementById('errorMessage');
        
        let selectedFile = null;
        
        // Format descriptions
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
            if (files.length > 0) {
                handleFileSelect(files[0]);
            }
        });
        
        fileInput.addEventListener('change', (e) => {
            if (e.target.files.length > 0) {
                handleFileSelect(e.target.files[0]);
            }
        });
        
        function handleFileSelect(file) {
            const validFormats = ['video/mp4', 'video/quicktime', 'video/x-msvideo', 
                                  'video/x-matroska', 'video/webm', 'video/x-flv', 
                                  'video/3gpp', 'video/mpeg'];
            const maxSize = 500 * 1024 * 1024; // 500MB
            
            if (!validFormats.includes(file.type) && !file.name.match(/\.(mp4|mov|avi|mkv|webm|flv|3gp|mpg|mpeg)$/i)) {
                showError('Unsupported file format. Please upload a valid video file.');
                return;
            }
            
            if (file.size > maxSize) {
                showError('File too large. Maximum size is 500MB.');
                return;
            }
            
            selectedFile = file;
            fileName.textContent = file.name;
            fileSize.textContent = formatFileSize(file.size);
            fileFormat.textContent = file.name.split('.').pop().toUpperCase();
            fileInfo.classList.add('show');
            hideError();
            checkFormValidity();
        }
        
        function formatFileSize(bytes) {
            if (bytes < 1024) return bytes + ' B';
            if (bytes < 1024 * 1024) return (bytes / 1024).toFixed(2) + ' KB';
            if (bytes < 1024 * 1024 * 1024) return (bytes / (1024 * 1024)).toFixed(2) + ' MB';
            return (bytes / (1024 * 1024 * 1024)).toFixed(2) + ' GB';
        }
        
        function checkFormValidity() {
            if (selectedFile && targetFormat.value) {
                convertBtn.disabled = false;
            } else {
                convertBtn.disabled = true;
            }
        }
        
        function showError(message) {
            errorMessage.textContent = message;
            errorMessage.classList.add('show');
            setTimeout(() => {
                errorMessage.classList.remove('show');
            }, 5000);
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
            
            // Show loading
            loading.classList.add('show');
            convertBtn.disabled = true;
            
            // The form will submit normally to UploadServlet
        });
    </script>
</body>
</html>