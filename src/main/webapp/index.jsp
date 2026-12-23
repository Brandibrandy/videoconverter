<!DOCTYPE html>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>

<%
    // Clear any previous session attributes for fresh start
    session.removeAttribute("uploadSuccess");
    session.removeAttribute("conversionStatus");
    session.removeAttribute("conversionError");
    session.removeAttribute("conversionProgress");
    session.removeAttribute("conversionProcessedSeconds");
    session.removeAttribute("conversionDurationSeconds");
    session.removeAttribute("conversionComplete");
    session.removeAttribute("conversionSuccess");
%>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0, user-scalable=yes">
    <meta name="theme-color" content="#176b55">
    <title>Convert Any Video Format Online Free</title>
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body { font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif; background: linear-gradient(135deg, #ffffff 0%, #c7c7c7 100%); min-height: 100vh; color: #333; }
        .container { max-width: 700px; margin: 0 auto; padding: 20px; }
        .header { text-align: center; padding: 16px 20px 24px; color: white; }
        .header h1 { font-size: clamp(1.8rem, 6vw, 2.5rem); margin-bottom: 10px; }
        .header p { font-size: clamp(0.9rem, 4vw, 1.1rem); opacity: 0.9; }
        .main-card { background: white; border-radius: 24px; padding: clamp(20px, 6vw, 35px); box-shadow: 0 25px 50px -12px rgba(0,0,0,0.25); }
        .upload-area { border: 2px dashed #cbd5e1; border-radius: 20px; padding: clamp(35px, 8vw, 50px) clamp(20px, 5vw, 30px); text-align: center; cursor: pointer; transition: all 0.3s ease; background: #f8fafc; }
        .upload-area:hover { border-color: #667eea; background: #f1f5f9; transform: translateY(-2px); }
        .upload-area.drag-over { border-color: #10b981; background: #ecfdf5; }
        .upload-icon { font-size: clamp(2.5rem, 8vw, 3.5rem); margin-bottom: 15px; display: inline-block; }
        .upload-area h3 { color: #1e293b; margin-bottom: 8px; font-size: clamp(1rem, 4vw, 1.2rem); }
        .upload-area p { color: #64748b; font-size: clamp(0.7rem, 3vw, 0.85rem); }
        #fileInput { display: none; }
        .file-info-card { background: linear-gradient(135deg, #667eea 0%, #764ba2 100%); border-radius: 20px; padding: 20px; color: white; animation: slideUp 0.5s ease; }
        @keyframes slideUp { from { opacity: 0; transform: translateY(30px); } to { opacity: 1; transform: translateY(0); } }
        .file-info-card .file-icon { font-size: 2.5rem; text-align: center; margin-bottom: 12px; }
        .file-info-card .file-name { font-size: 1rem; font-weight: 500; text-align: center; word-break: break-all; margin-bottom: 15px; }
        .file-details-grid { display: flex; justify-content: center; gap: 20px; flex-wrap: wrap; margin-bottom: 15px; }
        .file-detail-item { background: rgba(255,255,255,0.15); border-radius: 12px; padding: 8px 16px; text-align: center; }
        .file-detail-item .label { font-size: 0.7rem; opacity: 0.8; }
        .file-detail-item .value { font-size: 0.9rem; font-weight: 600; margin-top: 4px; }
        .change-file-btn { background: rgba(255,255,255,0.25); border: none; color: white; padding: 8px 20px; border-radius: 30px; cursor: pointer; font-size: 0.8rem; width: 100%; }
        .change-file-btn:hover { background: rgba(255,255,255,0.4); }
        .format-section { margin-top: 25px; }
        .format-section label { display: block; font-weight: 600; margin-bottom: 10px; color: #1e293b; font-size: 0.9rem; }
        .format-select { width: 100%; padding: 12px 15px; border: 2px solid #e2e8f0; border-radius: 12px; font-size: 0.95rem; cursor: pointer; background: white; }
        .format-select:focus { outline: none; border-color: #667eea; }
        .format-info { margin-top: 8px; font-size: 0.75rem; color: #64748b; }
        .convert-btn { width: 100%; margin-top: 25px; padding: 14px; background: linear-gradient(135deg, #667eea 0%, #764ba2 100%); color: white; border: none; border-radius: 12px; font-size: 1rem; font-weight: 600; cursor: pointer; }
        .convert-btn:hover:not(:disabled) { transform: translateY(-2px); box-shadow: 0 10px 25px -5px rgba(102,126,234,0.4); }
        .convert-btn:disabled { opacity: 0.5; cursor: not-allowed; }
        .conversion-section { margin-top: 25px; display: none; }
        .progress-bar { width: 100%; height: 30px; background: #e2e8f0; border-radius: 20px; overflow: hidden; }
        .progress-fill { width: 0%; height: 100%; background: linear-gradient(90deg, #667eea, #764ba2); transition: width 0.3s ease; display: flex; align-items: center; justify-content: center; color: white; font-weight: bold; font-size: 0.8rem; }
        .progress-text { color: #334155; font-size: 0.95rem; font-weight: 600; line-height: 1.5; margin-top: 12px; text-align: center; }
        .spinner-container { margin: 20px auto; position: relative; width: 50px; height: 50px; }
        .spinner { position: absolute; width: 100%; height: 100%; border: 3px solid #e2e8f0; border-top: 3px solid #667eea; border-radius: 50%; animation: spin 1s linear infinite; }
        .spinner-inner { position: absolute; top: 12px; left: 12px; width: 26px; height: 26px; border: 2px solid #e2e8f0; border-bottom: 2px solid #764ba2; border-radius: 50%; animation: spinReverse 0.6s linear infinite; }
        @keyframes spin { 0% { transform: rotate(0deg); } 100% { transform: rotate(360deg); } }
        @keyframes spinReverse { 0% { transform: rotate(0deg); } 100% { transform: rotate(-360deg); } }
        .time-elapsed { font-size: 0.8rem; color: #94a3b8; margin-top: 12px; text-align: center; font-family: monospace; }
        .success-message { background: linear-gradient(135deg, #f0fdf4 0%, #dcfce7 100%); border-radius: 16px; padding: 20px; text-align: center; margin-top: 20px; display: none; border: 1px solid #bbf7d0; }
        .success-message p { color: #166534; font-weight: 600; margin-bottom: 15px; }
        .btn-download { background: linear-gradient(135deg, #22c55e 0%, #16a34a 100%); color: white; border: none; padding: 12px 28px; border-radius: 40px; font-size: 0.9rem; font-weight: 600; cursor: pointer; }
        .btn-reset { margin-top: 12px; background: #e2e8f0; color: #1e293b; border: none; padding: 10px 24px; border-radius: 40px; font-size: 0.85rem; cursor: pointer; }
        .supported-formats { margin-top: 25px; padding-top: 20px; border-top: 1px solid #e2e8f0; }
        .supported-formats h4 { color: #1e293b; margin-bottom: 12px; font-size: 0.85rem; }
        .format-badges { display: flex; flex-wrap: wrap; justify-content: center; gap: 8px; }
        .badge { padding: 4px 12px; background: #f1f5f9; border-radius: 30px; font-size: 0.7rem; color: #475569; cursor: pointer; }
        .badge:hover { background: linear-gradient(135deg, #667eea 0%, #764ba2 100%); color: white; }
        .toast-message { position: fixed; bottom: 30px; right: 30px; background: #1e293b; color: white; padding: 12px 24px; border-radius: 50px; z-index: 1000; animation: slideInUp 0.3s ease, fadeOut 0.3s ease 2.7s forwards; }
        @keyframes slideInUp { from { transform: translateY(100%); opacity: 0; } to { transform: translateY(0); opacity: 1; } }
        @keyframes fadeOut { to { opacity: 0; visibility: hidden; } }
        .error-message { background: #fef2f2; color: #dc2626; padding: 12px; border-radius: 12px; margin-top: 15px; display: none; text-align: center; }
        .error-message.show { display: block; }
        .loading-overlay { position: fixed; top: 0; left: 0; width: 100%; height: 100%; background: rgba(0,0,0,0.8); display: none; justify-content: center; align-items: center; z-index: 2000; }
        .loading-overlay.show { display: flex; }
        .loading-content { background: white; border-radius: 24px; padding: 35px; text-align: center; min-width: 250px; }
        .loading-spinner { width: 50px; height: 50px; margin: 0 auto 20px; position: relative; }
        .loading-spinner::before { content: ''; position: absolute; width: 100%; height: 100%; border-radius: 50%; border: 3px solid #e2e8f0; border-top: 3px solid #667eea; animation: spin 1s linear infinite; }
        .footer-note { text-align: center; margin-top: 20px; color: rgba(255,255,255,0.6); font-size: 0.7rem; }
        @media (max-width: 480px) { .container { padding: 15px; } .toast-message { bottom: 20px; right: 20px; left: 20px; text-align: center; } }
    </style>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/site.css">
</head>
<body>
    <jsp:include page="header.jsp" />
    
    <div class="container">
        <div class="header">
            <h1 class="visually-hidden">Video Converter</h1>
            <p class="hero-tagline"><span class="tagline-primary">Convert common video formats</span> in your browser with <span class="tagline-status">clear status</span> and a <span class="tagline-download">direct download.</span></p>
        </div>
        
        <div class="main-card">
            <button type="button" id="uploadArea" class="upload-area">
                <svg class="icon upload-icon" aria-hidden="true" focusable="false"><use href="${pageContext.request.contextPath}/assets/icons.svg#upload"></use></svg>
                <span class="upload-title">Click or drag and drop to upload</span>
                <span class="upload-hint">MP4, MOV, AVI, MKV, WEBM, FLV, 3GP, MPG/MPEG, or M4V<br>Maximum 2 GB</span>
            </button>
            <input type="file" name="videoFile" id="fileInput" accept="video/*" aria-label="Choose a video to convert" hidden>
            
            <div id="fileInfoCard" style="display: none;">
                <div class="file-info-card">
                    <div class="file-preview-frame" id="filePreviewFrame">
                        <svg class="icon icon-large file-preview-placeholder" id="filePreviewPlaceholder" aria-hidden="true" focusable="false"><use href="${pageContext.request.contextPath}/assets/icons.svg#file-video"></use></svg>
                        <video class="source-preview" id="sourcePreview" controls playsinline preload="metadata" aria-label="Preview of the selected video" hidden></video>
                    </div>
                    <p class="preview-unavailable" id="previewUnavailable" role="status" aria-live="polite" hidden>
                        Preview is not available for this format or browser. You can still convert the selected video.
                    </p>
                    <div class="file-name" id="displayFileName"></div>
                    <div class="file-details-grid">
                        <div class="file-detail-item"><div class="label">Size</div><div class="value" id="displayFileSize"></div></div>
                        <div class="file-detail-item"><div class="label">Format</div><div class="value" id="displayFileFormat"></div></div>
                    </div>
                    <button type="button" class="change-file-btn" onclick="resetFile()"><svg class="icon" aria-hidden="true" focusable="false"><use href="${pageContext.request.contextPath}/assets/icons.svg#folder"></use></svg> Change file</button>
                </div>
            </div>
            
            <div class="format-section">
                <label id="formatLabel" for="formatPicker">
                    <span class="format-label-action">Convert</span>
                    <span class="format-label-subject">video format</span>
                    <span class="format-label-from" id="sourceFormatLead" hidden>from</span>
                    <span class="source-format-badge" id="sourceFormatBadge" hidden></span>
                    <span class="format-label-to">to</span>
                </label>
                <input type="hidden" id="targetFormat" name="targetFormat" value="">
                <div class="format-picker-wrap">
                    <button type="button" id="formatPicker" class="format-picker" role="combobox" aria-labelledby="formatLabel formatPickerValue" aria-haspopup="listbox" aria-expanded="false" aria-controls="formatOptions" aria-describedby="formatInfo">
                        <span id="formatPickerValue">Select format...</span>
                        <svg class="icon picker-chevron" aria-hidden="true" focusable="false"><use href="${pageContext.request.contextPath}/assets/icons.svg#chevron-down"></use></svg>
                    </button>
                    <ul id="formatOptions" class="format-options" role="listbox" aria-labelledby="formatLabel" hidden>
                        <li id="format-option-mp4" role="option" aria-selected="false" data-value="mp4">MP4 (Most compatible)</li>
                        <li id="format-option-mov" role="option" aria-selected="false" data-value="mov">MOV (Apple QuickTime)</li>
                        <li id="format-option-avi" role="option" aria-selected="false" data-value="avi">AVI (Windows legacy)</li>
                        <li id="format-option-mkv" role="option" aria-selected="false" data-value="mkv">MKV (High quality)</li>
                        <li id="format-option-webm" role="option" aria-selected="false" data-value="webm">WEBM (Web optimized)</li>
                        <li id="format-option-gif" role="option" aria-selected="false" data-value="gif">GIF (Animated image)</li>
                        <li id="format-option-flv" role="option" aria-selected="false" data-value="flv">FLV (Flash video)</li>
                        <li id="format-option-3gp" role="option" aria-selected="false" data-value="3gp">3GP (Mobile devices)</li>
                        <li id="format-option-mpg" role="option" aria-selected="false" data-value="mpg">MPG (MPEG format)</li>
                    </ul>
                </div>
                <div class="format-info" id="formatInfo" aria-live="polite"></div>
            </div>
            
            <button class="convert-btn" id="convertBtn" disabled>Convert video</button>
            
            <div id="conversionSection" class="conversion-section">
                <div class="spinner-container"><div class="spinner"></div><div class="spinner-inner"></div></div>
                <div class="progress-bar" role="progressbar" aria-label="Video conversion progress" aria-valuemin="0" aria-valuemax="100" aria-valuetext="Waiting for conversion progress"><div class="progress-fill is-indeterminate" id="progressFill"></div></div>
                <div class="progress-text" id="progressText" role="status" aria-live="polite">Preparing your conversion...</div>
                <div class="time-elapsed" id="timeElapsed">Elapsed: 00:00</div>
            </div>
            
            <div id="successSection" class="success-message" role="status" aria-live="polite">
                <p><svg class="icon" aria-hidden="true" focusable="false"><use href="${pageContext.request.contextPath}/assets/icons.svg#check-circle"></use></svg> Conversion completed successfully!</p>
                <button onclick="downloadFile()" class="btn-download"><svg class="icon" aria-hidden="true" focusable="false"><use href="${pageContext.request.contextPath}/assets/icons.svg#download"></use></svg> Download converted video</button>
                <div><button onclick="resetAll()" class="btn-reset"><svg class="icon" aria-hidden="true" focusable="false"><use href="${pageContext.request.contextPath}/assets/icons.svg#refresh"></use></svg> Convert another video</button></div>
            </div>
            
            <div class="supported-formats">
                <h4><svg class="icon" aria-hidden="true" focusable="false"><use href="${pageContext.request.contextPath}/assets/icons.svg#format"></use></svg> Supported formats</h4>
                <div class="format-badges">
                    <button type="button" class="badge" onclick="selectFormat('mp4')">MP4</button>
                    <button type="button" class="badge" onclick="selectFormat('mov')">MOV</button>
                    <button type="button" class="badge" onclick="selectFormat('avi')">AVI</button>
                    <button type="button" class="badge" onclick="selectFormat('mkv')">MKV</button>
                    <button type="button" class="badge" onclick="selectFormat('webm')">WEBM</button>
                    <button type="button" class="badge" onclick="selectFormat('gif')">GIF</button>
                    <button type="button" class="badge" onclick="selectFormat('flv')">FLV</button>
                    <button type="button" class="badge" onclick="selectFormat('3gp')">3GP</button>
                    <button type="button" class="badge" onclick="selectFormat('mpg')">MPG</button>
                </div>
            </div>
            
            <div class="error-message" id="errorMessage" role="alert" aria-live="assertive"></div>
        </div>
        <div class="footer-note">Per-session temporary storage • 2 GB upload limit</div>
    </div>
    
    <div id="loadingOverlay" class="loading-overlay" role="status" aria-live="polite" aria-hidden="true">
        <div class="loading-content">
            <svg class="icon upload-progress-icon" aria-hidden="true" focusable="false"><use href="${pageContext.request.contextPath}/assets/icons.svg#upload"></use></svg>
            <p class="upload-progress-heading">Uploading your video</p>
            <div class="upload-progress-bar" id="uploadProgressBar" role="progressbar" aria-label="Video upload progress" aria-valuemin="0" aria-valuemax="100" aria-valuetext="Preparing upload">
                <div class="upload-progress-fill is-indeterminate" id="uploadProgressFill"></div>
            </div>
            <p class="upload-progress-text" id="uploadProgressText" aria-live="polite">Preparing your upload...</p>
        </div>
    </div>
    
    <jsp:include page="footer.jsp" />
    
    <script>
        const uploadArea = document.getElementById('uploadArea');
        const fileInput = document.getElementById('fileInput');
        const fileInfoCard = document.getElementById('fileInfoCard');
        const sourcePreview = document.getElementById('sourcePreview');
        const filePreviewPlaceholder = document.getElementById('filePreviewPlaceholder');
        const previewUnavailable = document.getElementById('previewUnavailable');
        const displayFileName = document.getElementById('displayFileName');
        const displayFileSize = document.getElementById('displayFileSize');
        const displayFileFormat = document.getElementById('displayFileFormat');
        const sourceFormatLead = document.getElementById('sourceFormatLead');
        const sourceFormatBadge = document.getElementById('sourceFormatBadge');
        const convertBtn = document.getElementById('convertBtn');
        const targetFormat = document.getElementById('targetFormat');
        const formatPicker = document.getElementById('formatPicker');
        const formatPickerValue = document.getElementById('formatPickerValue');
        const formatOptions = document.getElementById('formatOptions');
        const formatOptionItems = Array.from(formatOptions.querySelectorAll('[role="option"]'));
        const formatInfo = document.getElementById('formatInfo');
        const loadingOverlay = document.getElementById('loadingOverlay');
        const uploadProgressBar = document.getElementById('uploadProgressBar');
        const uploadProgressFill = document.getElementById('uploadProgressFill');
        const uploadProgressText = document.getElementById('uploadProgressText');
        const errorMessage = document.getElementById('errorMessage');
        const conversionSection = document.getElementById('conversionSection');
        const successSection = document.getElementById('successSection');
        const progressFill = document.getElementById('progressFill');
        const progressText = document.getElementById('progressText');
        const timeElapsed = document.getElementById('timeElapsed');
        
        let selectedFile = null;
        let startTime = null;
        let elapsedInterval = null;
        let pollInterval = null;
        let previewObjectUrl = null;
        let lastUploadAnnouncement = 0;
        let latestProgressPercent = 0;
        
        const formatDescriptions = {
            'mp4': 'MPEG-4 (Best compatibility across all devices)',
            'mov': 'QuickTime (Native Apple format)',
            'avi': 'Audio Video Interleave (Legacy Windows format)',
            'mkv': 'Matroska (Supports multiple audio/subtitle tracks)',
            'webm': 'WebM (Optimized for web playback)',
            'gif': 'GIF (Animated image)',
            'flv': 'Flash Video (Legacy web format)',
            '3gp': '3GPP (For mobile devices)',
            'mpg': 'MPEG (Standard for video CDs)'
        };
        
        function selectFormat(format) {
            targetFormat.value = format;
            targetFormat.dispatchEvent(new Event('change'));
            document.querySelector('.format-section').scrollIntoView({ behavior: 'smooth', block: 'center' });
        }

        function syncFormatPicker() {
            const selectedOption = formatOptionItems.find(function (option) {
                return option.dataset.value === targetFormat.value;
            });
            formatPickerValue.textContent = selectedOption ? selectedOption.textContent : 'Select format...';
            formatOptionItems.forEach(function (option) {
                const selected = option.dataset.value === targetFormat.value;
                option.setAttribute('aria-selected', String(selected));
            });
            setActiveFormatOption(Math.max(0, formatOptionItems.findIndex(function (option) {
                return option.dataset.value === targetFormat.value;
            })));
        }

        let activeFormatIndex = 0;

        function setActiveFormatOption(index) {
            activeFormatIndex = index;
            formatPicker.setAttribute('aria-activedescendant', formatOptionItems[index].id);
            formatOptionItems.forEach(function (option, optionIndex) {
                option.classList.toggle('is-active', optionIndex === index);
            });
            formatOptionItems[index].scrollIntoView({ block: 'nearest' });
        }

        function closeFormatPicker(returnFocus) {
            formatOptions.hidden = true;
            formatPicker.setAttribute('aria-expanded', 'false');
            formatPicker.removeAttribute('aria-activedescendant');
            formatPicker.classList.remove('is-open');
            formatOptions.classList.remove('opens-up');
            if (returnFocus) formatPicker.focus();
        }

        function openFormatPicker(firstOption) {
            formatOptions.hidden = false;
            formatPicker.setAttribute('aria-expanded', 'true');
            formatPicker.classList.add('is-open');
            const pickerBounds = formatPicker.getBoundingClientRect();
            const popupHeight = formatOptions.getBoundingClientRect().height;
            const spaceBelow = window.innerHeight - pickerBounds.bottom;
            formatOptions.classList.toggle('opens-up', spaceBelow < popupHeight + 12 && pickerBounds.top > spaceBelow);
            const selectedIndex = formatOptionItems.findIndex(function (option) {
                return option.dataset.value === targetFormat.value;
            });
            setActiveFormatOption(firstOption ? 0 : (selectedIndex < 0 ? 0 : selectedIndex));
        }

        function chooseFormat(option) {
            targetFormat.value = option.dataset.value;
            targetFormat.dispatchEvent(new Event('change', { bubbles: true }));
            closeFormatPicker(true);
        }

        formatPicker.addEventListener('click', function () {
            if (formatOptions.hidden) openFormatPicker(false);
            else closeFormatPicker(false);
        });

        formatPicker.addEventListener('keydown', function (event) {
            if (formatOptions.hidden && (event.key === 'ArrowDown' || event.key === 'Enter' || event.key === ' ')) {
                event.preventDefault();
                openFormatPicker(event.key === 'ArrowDown' && !targetFormat.value);
                return;
            }
            if (formatOptions.hidden) return;
            let nextIndex = activeFormatIndex;
            if (event.key === 'ArrowDown') nextIndex = Math.min(activeFormatIndex + 1, formatOptionItems.length - 1);
            else if (event.key === 'ArrowUp') nextIndex = Math.max(activeFormatIndex - 1, 0);
            else if (event.key === 'Home') nextIndex = 0;
            else if (event.key === 'End') nextIndex = formatOptionItems.length - 1;
            else if (event.key === 'Enter' || event.key === ' ') {
                event.preventDefault();
                chooseFormat(formatOptionItems[activeFormatIndex]);
                return;
            } else if (event.key === 'Escape' || event.key === 'Tab') {
                closeFormatPicker(true);
                return;
            } else {
                return;
            }
            event.preventDefault();
            setActiveFormatOption(nextIndex);
        });

        formatOptions.addEventListener('click', function (event) {
            const option = event.target.closest('[role="option"]');
            if (option) chooseFormat(option);
        });

        formatOptions.addEventListener('pointerover', function (event) {
            const option = event.target.closest('[role="option"]');
            if (option) setActiveFormatOption(formatOptionItems.indexOf(option));
        });

        document.addEventListener('click', function (event) {
            if (!formatPicker.contains(event.target) && !formatOptions.contains(event.target) && !formatOptions.hidden) {
                closeFormatPicker(false);
            }
        });
        
        function showToast(message) {
            if (window.showAppNotification) window.showAppNotification(message, 'success');
        }
        
        targetFormat.addEventListener('change', function() {
            const format = this.value;
            formatInfo.textContent = formatDescriptions[format] || '';
            syncFormatPicker();
            checkFormValidity();
        });
        
        uploadArea.addEventListener('click', () => fileInput.click());
        uploadArea.addEventListener('dragover', (e) => { e.preventDefault(); uploadArea.classList.add('drag-over'); });
        uploadArea.addEventListener('dragleave', () => { uploadArea.classList.remove('drag-over'); });
        uploadArea.addEventListener('drop', (e) => {
            e.preventDefault();
            uploadArea.classList.remove('drag-over');
            if (e.dataTransfer.files.length > 0) handleFileSelect(e.dataTransfer.files[0]);
        });
        fileInput.addEventListener('change', (e) => { if (e.target.files.length > 0) handleFileSelect(e.target.files[0]); });
        
        function handleFileSelect(file) {
            const maxSize = 2 * 1024 * 1024 * 1024;
            if (file.size > maxSize) {
                clearSelectedFile();
                showError('This video exceeds the 2 GB upload limit. Choose a smaller file.');
                return;
            }
            const extension = file.name.includes('.') ? file.name.split('.').pop().toLowerCase() : '';
            const supportedInputFormats = ['mp4', 'mov', 'avi', 'mkv', 'webm', 'flv', '3gp', 'mpg', 'mpeg', 'm4v'];
            if (!supportedInputFormats.includes(extension)) {
                clearSelectedFile();
                showError('This file type is not supported. Choose a supported video format listed above.');
                return;
            }
            clearVideoPreview();
            selectedFile = file;
            sourceFormatLead.hidden = false;
            sourceFormatBadge.hidden = false;
            sourceFormatBadge.textContent = extension.toUpperCase();
            prepareVideoPreview(file);
            displayFileName.textContent = file.name;
            displayFileName.title = file.name;
            displayFileSize.textContent = formatFileSize(file.size);
            displayFileFormat.textContent = extension.toUpperCase();
            uploadArea.style.display = 'none';
            fileInfoCard.style.display = 'block';
            hideError();
            checkFormValidity();
            showToast('Video loaded successfully');
        }

        function prepareVideoPreview(file) {
            const objectUrl = URL.createObjectURL(file);
            previewObjectUrl = objectUrl;
            sourcePreview.onloadedmetadata = function () {
                if (previewObjectUrl !== objectUrl) return;
                sourcePreview.hidden = false;
                filePreviewPlaceholder.classList.add('is-hidden');
                previewUnavailable.hidden = true;
            };
            sourcePreview.onerror = function () {
                if (previewObjectUrl !== objectUrl) return;
                sourcePreview.hidden = true;
                filePreviewPlaceholder.classList.remove('is-hidden');
                previewUnavailable.hidden = false;
            };
            sourcePreview.src = objectUrl;
            sourcePreview.load();
        }

        function clearVideoPreview() {
            sourcePreview.pause();
            sourcePreview.onloadedmetadata = null;
            sourcePreview.onerror = null;
            sourcePreview.removeAttribute('src');
            sourcePreview.hidden = true;
            sourcePreview.load();
            if (previewObjectUrl) URL.revokeObjectURL(previewObjectUrl);
            previewObjectUrl = null;
            filePreviewPlaceholder.classList.remove('is-hidden');
            previewUnavailable.hidden = true;
        }

        function clearSelectedFile() {
            selectedFile = null;
            fileInput.value = '';
            clearVideoPreview();
            fileInfoCard.style.display = 'none';
            uploadArea.style.display = 'block';
            sourceFormatLead.hidden = true;
            sourceFormatBadge.hidden = true;
            sourceFormatBadge.textContent = '';
            targetFormat.value = '';
            syncFormatPicker();
            formatInfo.textContent = '';
            checkFormValidity();
        }
        
        function resetFile() {
            clearSelectedFile();
            showToast('File selection cleared');
        }

        async function fullReset() {
            try {
                const response = await fetch('${pageContext.request.contextPath}/clear', {
                    method: 'POST',
                    cache: 'no-store'
                });
                if (!response.ok) {
                    showError('We could not clear this session. Please try again.');
                    return;
                }
                window.location.reload();
            } catch (err) {
                showError('We could not reach the server to clear this session. Check your connection and try again.');
            }
        }
        
        function resetAll() {
            stopConversionTimers();
            fullReset();
        }
        
        function downloadFile() {
            window.location.href = '${pageContext.request.contextPath}/download';
        }
        
        function formatFileSize(bytes) {
            if (bytes < 1024) return bytes + ' B';
            if (bytes < 1024 * 1024) return (bytes / 1024).toFixed(1) + ' KB';
            if (bytes < 1024 * 1024 * 1024) return (bytes / (1024 * 1024)).toFixed(1) + ' MB';
            return (bytes / (1024 * 1024 * 1024)).toFixed(2) + ' GB';
        }
        
        function checkFormValidity() {
            convertBtn.disabled = !(selectedFile && targetFormat.value);
        }
        
        function showError(message) {
            errorMessage.textContent = message;
            errorMessage.classList.add('show');
            if (window.showAppNotification) window.showAppNotification(message, 'error');
        }
        
        function hideError() {
            errorMessage.classList.remove('show');
            errorMessage.textContent = '';
        }
        
        function updateElapsedTime() {
            if (!startTime) return;
            const elapsed = Math.floor((Date.now() - startTime) / 1000);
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
            updateElapsedTime();
        }
        
        function resetUploadProgress() {
            uploadProgressFill.classList.add('is-indeterminate');
            uploadProgressFill.style.width = '0%';
            uploadProgressBar.removeAttribute('aria-valuenow');
            uploadProgressBar.setAttribute('aria-valuetext', 'Preparing upload');
            uploadProgressText.textContent = 'Preparing your upload...';
            lastUploadAnnouncement = 0;
        }

        function updateUploadProgress(event) {
            if (!event.lengthComputable || event.total <= 0) {
                uploadProgressText.textContent = 'Uploading your video...';
                return;
            }
            const percent = Math.max(0, Math.min(100, Math.floor(event.loaded / event.total * 100)));
            uploadProgressFill.classList.remove('is-indeterminate');
            uploadProgressFill.style.width = percent + '%';
            uploadProgressBar.setAttribute('aria-valuenow', String(percent));
            uploadProgressBar.setAttribute('aria-valuetext', 'Upload ' + percent + ' percent complete');

            const now = Date.now();
            if (now - lastUploadAnnouncement >= 500 || percent === 100) {
                const loaded = Math.min(event.loaded, selectedFile.size);
                uploadProgressText.textContent = 'Uploading ' + formatFileSize(loaded) + ' of ' +
                    formatFileSize(selectedFile.size) + ' (' + percent + '%)';
                lastUploadAnnouncement = now;
            }
        }

        function finishUploadProgress() {
            uploadProgressFill.classList.remove('is-indeterminate');
            uploadProgressFill.style.width = '100%';
            uploadProgressBar.setAttribute('aria-valuenow', '100');
            uploadProgressBar.setAttribute('aria-valuetext', 'Upload complete');
            uploadProgressText.textContent = 'Upload complete. Preparing your conversion...';
        }

        function hideUploadOverlay() {
            loadingOverlay.classList.remove('show');
            loadingOverlay.setAttribute('aria-hidden', 'true');
        }

        function uploadErrorMessage(status) {
            if (status === 413) return 'This video exceeds the 2 GB upload limit. Choose a smaller file.';
            if (status === 400) return 'The upload was not accepted. Check that the selected file is a supported video under 2 GB.';
            if (status === 404) return 'The upload service is unavailable. Reload the page and try again.';
            return 'The video could not be uploaded. Check the file and try again.';
        }

        function uploadFile() {
            const formData = new FormData();
            formData.append('videoFile', selectedFile);
            formData.append('targetFormat', targetFormat.value);
            
            loadingOverlay.classList.add('show');
            loadingOverlay.setAttribute('aria-hidden', 'false');
            resetUploadProgress();
            
            const request = new XMLHttpRequest();
            request.upload.addEventListener('progress', updateUploadProgress);
            request.upload.addEventListener('load', finishUploadProgress);
            request.addEventListener('load', function () {
                hideUploadOverlay();
                if (request.status >= 200 && request.status < 300) {
                    startConversion();
                    return;
                }
                showError(uploadErrorMessage(request.status));
            });
            request.addEventListener('error', function () {
                hideUploadOverlay();
                showError('The upload could not reach the server. Check your connection and try again.');
            });
            request.addEventListener('abort', function () {
                hideUploadOverlay();
                showError('The upload was cancelled. Select the video again to retry.');
            });

            try {
                request.open('POST', '${pageContext.request.contextPath}/upload');
                request.send(formData);
            } catch (err) {
                hideUploadOverlay();
                showError('The upload could not be started. Check the file and try again.');
            }
        }
        
        function stopConversionTimers() {
            if (elapsedInterval) clearInterval(elapsedInterval);
            if (pollInterval) clearInterval(pollInterval);
            elapsedInterval = null;
            pollInterval = null;
        }

        function failConversion(message) {
            stopConversionTimers();
            conversionSection.style.display = 'none';
            convertBtn.disabled = false;
            showError(message);
        }

        function finishConversion() {
            stopConversionTimers();
            latestProgressPercent = 100;
            progressFill.style.width = '100%';
            progressFill.textContent = '100%';
            progressFill.classList.remove('is-indeterminate');
            progressFill.parentElement.setAttribute('aria-valuenow', '100');
            progressFill.parentElement.removeAttribute('aria-valuetext');
            progressText.textContent = 'Conversion completed successfully.';
            conversionSection.style.display = 'none';
            successSection.style.display = 'block';
            showToast('Video conversion completed successfully.');
        }

        function startConversion() {
            stopConversionTimers();
            
            conversionSection.style.display = 'block';
            successSection.style.display = 'none';
            convertBtn.disabled = true;
            progressFill.classList.add('is-indeterminate');
            progressFill.style.width = '';
            progressFill.textContent = '';
            progressFill.parentElement.removeAttribute('aria-valuenow');
            progressFill.parentElement.setAttribute('aria-valuetext', 'Conversion in progress');
            progressText.textContent = 'Converting your video...';
            startTime = Date.now();
            latestProgressPercent = 0;
            timeElapsed.textContent = 'Elapsed: 00:00';
            elapsedInterval = setInterval(updateElapsedTime, 1000);
            
            fetch('${pageContext.request.contextPath}/convert', {
                method: 'POST',
                headers: { 'Content-Type': 'application/x-www-form-urlencoded' }
            })
            .then(res => {
                if (!res.ok) throw new Error('Conversion could not be started.');
                return res.json();
            })
            .then(data => {
                if (data.started === true) {
                    let consecutivePollFailures = 0;
                    pollInterval = setInterval(async () => {
                        try {
                            const response = await fetch('${pageContext.request.contextPath}/convert', {
                                cache: 'no-store',
                                headers: { 'Cache-Control': 'no-cache' }
                            });
                            if (!response.ok) throw new Error('Status check failed.');
                            const pollData = await response.json();
                            consecutivePollFailures = 0;
                            updateConversionProgress(pollData);
                            
                            if (pollData.status === 'completed' || pollData.success === true) {
                                finishConversion();
                            } else if (pollData.status === 'failed') {
                                failConversion('The video could not be converted. Try again or choose a different output format.');
                            }
                        } catch (err) {
                            consecutivePollFailures++;
                            if (consecutivePollFailures >= 3) {
                                failConversion('The connection was lost while checking conversion status. Please try again.');
                            }
                        }
                    }, 2000);
                } else if (data.success === true) {
                    finishConversion();
                } else {
                    failConversion('The conversion could not be started. Please try again.');
                }
            })
            .catch(() => {
                failConversion('The conversion could not be started. Check your connection and try again.');
            });
        }
        
        convertBtn.addEventListener('click', function() {
            if (!selectedFile || !targetFormat.value) {
                showError('Please select a file and target format');
                return;
            }
            uploadFile();
        });
    </script>
</body>
</html>