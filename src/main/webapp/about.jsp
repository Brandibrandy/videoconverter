<!DOCTYPE html>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>About Us - Video Converter</title>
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
            max-width: 1000px;
            margin: 0 auto;
            padding: 40px 20px;
        }
        
        .about-card {
            background: white;
            border-radius: 20px;
            padding: 50px;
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
        
        h1 {
            color: #667eea;
            margin-bottom: 20px;
            font-size: 2.5rem;
        }
        
        .section {
            margin: 30px 0;
        }
        
        .section h2 {
            color: #764ba2;
            margin-bottom: 15px;
            font-size: 1.5rem;
        }
        
        .section p {
            color: #666;
            line-height: 1.6;
            margin-bottom: 10px;
        }
        
        .features {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
            gap: 20px;
            margin: 30px 0;
        }
        
        .feature {
            padding: 20px;
            background: #f8f9ff;
            border-radius: 10px;
            text-align: center;
        }
        
        .feature-icon {
            font-size: 2.5rem;
            margin-bottom: 10px;
        }
        
        .feature h3 {
            color: #667eea;
            margin-bottom: 10px;
        }
        
        .feature p {
            font-size: 0.9rem;
        }
        
        @media (max-width: 768px) {
            .about-card {
                padding: 30px 20px;
            }
            
            h1 {
                font-size: 2rem;
            }
        }
    </style>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/site.css">
</head>
<body>
    <jsp:include page="header.jsp" />
    
    <div class="container">
        <div class="about-card">
            <h1>About Video Converter</h1>
            
            <div class="section">
                <p>Video Converter is a browser-based tool for converting video files between supported formats. Choose a video, select an output format, and download the result when conversion finishes.</p>
            </div>
            
            <div class="features">
                <div class="feature">
                    <div class="feature-icon"><svg class="icon" aria-hidden="true" focusable="false"><use href="${pageContext.request.contextPath}/assets/icons.svg#bolt"></use></svg></div>
                    <h3>Video conversion</h3>
                    <p>Convert your video to one of the formats available on this page.</p>
                </div>
                <div class="feature">
                    <div class="feature-icon"><svg class="icon" aria-hidden="true" focusable="false"><use href="${pageContext.request.contextPath}/assets/icons.svg#lock"></use></svg></div>
                    <h3>Session storage</h3>
                    <p>Files are stored temporarily in a per-session directory. Clear the session to remove its files.</p>
                </div>
                <div class="feature">
                    <div class="feature-icon"><svg class="icon" aria-hidden="true" focusable="false"><use href="${pageContext.request.contextPath}/assets/icons.svg#format"></use></svg></div>
                    <h3>Multiple formats</h3>
                    <p>Common video formats are supported, with GIF available as an output.</p>
                </div>
                <div class="feature">
                    <div class="feature-icon"><svg class="icon" aria-hidden="true" focusable="false"><use href="${pageContext.request.contextPath}/assets/icons.svg#badge-check"></use></svg></div>
                    <h3>100% Free</h3>
                    <p>No registration, no hidden fees</p>
                </div>
            </div>
            
            <div class="section">
                <h2>How It Works</h2>
                <p>1. Upload your video file (max 2 GB)</p>
                <p>2. Select the output format you want</p>
                <p>3. Click Convert and wait a few moments</p>
                <p>4. Download your converted video</p>
            </div>
            
        </div>
    </div>
    
    <jsp:include page="footer.jsp" />
</body>
</html> 