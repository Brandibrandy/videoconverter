<!DOCTYPE html>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>FAQ - Video Converter</title>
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
            max-width: 900px;
            margin: 0 auto;
            padding: 40px 20px;
        }
        
        .faq-card {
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
            margin-bottom: 30px;
        }
        
        .faq-item {
            margin-bottom: 25px;
            border-bottom: 1px solid #e0e0e0;
            padding-bottom: 20px;
        }
        
        .faq-question {
            font-size: 1.1rem;
            font-weight: 600;
            color: #764ba2;
            margin-bottom: 10px;
            cursor: pointer;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }
        
        .faq-question:hover {
            color: #667eea;
        }
        
        .faq-answer {
            color: #666;
            line-height: 1.6;
            display: none;
            margin-top: 10px;
        }
        
        .faq-answer.show {
            display: block;
            animation: slideDown 0.3s ease;
        }
        
        @keyframes slideDown {
            from {
                opacity: 0;
                transform: translateY(-10px);
            }
            to {
                opacity: 1;
                transform: translateY(0);
            }
        }
        
        .toggle-icon {
            font-size: 1.2rem;
            transition: transform 0.3s;
        }
        
        .toggle-icon.rotated {
            transform: rotate(45deg);
        }
        
        @media (max-width: 768px) {
            .faq-card {
                padding: 30px 20px;
            }
        }
    </style>
</head>
<body>
    <jsp:include page="header.jsp" />
    
    <div class="container">
        <div class="faq-card">
            <h1>Frequently Asked Questions</h1>
            
            <div class="faq-item">
                <div class="faq-question" onclick="toggleAnswer(this)">
                    What video formats do you support?
                    <span class="toggle-icon">+</span>
                </div>
                <div class="faq-answer">
                    We support all major video formats including MP4, MOV, AVI, MKV, WEBM, FLV, 3GP, MPG, and can convert to GIF as well. Both input and output support these formats.
                </div>
            </div>
            
            <div class="faq-item">
                <div class="faq-question" onclick="toggleAnswer(this)">
                    Is there a file size limit?
                    <span class="toggle-icon">+</span>
                </div>
                <div class="faq-answer">
                    Yes, the maximum file size is 500MB. This ensures reasonable conversion times and server stability. For larger files, we recommend using desktop software.
                </div>
            </div>
            
            <div class="faq-item">
                <div class="faq-question" onclick="toggleAnswer(this)">
                    How long are my files kept on your server?
                    <span class="toggle-icon">+</span>
                </div>
                <div class="faq-answer">
                    Files are automatically deleted after 1 hour from upload or after you download them. We do not store any files permanently for privacy and security reasons.
                </div>
            </div>
            
            <div class="faq-item">
                <div class="faq-question" onclick="toggleAnswer(this)">
                    Is my video private and secure?
                    <span class="toggle-icon">+</span>
                </div>
                <div class="faq-answer">
                    Absolutely! Your videos are processed securely and are never shared with third parties. Files are stored temporarily with random names and automatically deleted. We don't track or store any personal information.
                </div>
            </div>
            
            <div class="faq-item">
                <div class="faq-question" onclick="toggleAnswer(this)">
                    How long does conversion take?
                    <span class="toggle-icon">+</span>
                </div>
                <div class="faq-answer">
                    Conversion time depends on file size and format. Small videos (under 50MB) typically convert in 30-60 seconds. Larger files may take 2-5 minutes. GIF conversions are usually faster.
                </div>
            </div>
            
            <div class="faq-item">
                <div class="faq-question" onclick="toggleAnswer(this)">
                    Why do I need FFmpeg installed?
                    <span class="toggle-icon">+</span>
                </div>
                <div class="faq-answer">
                    FFmpeg is the powerful open-source engine that handles all video conversions. For the web application to work, FFmpeg must be installed on the server. On your local machine, you don't need FFmpeg installed to use the website.
                </div>
            </div>
            
            <div class="faq-item">
                <div class="faq-question" onclick="toggleAnswer(this)">
                    Can I convert copyrighted videos?
                    <span class="toggle-icon">+</span>
                </div>
                <div class="faq-answer">
                    You should only convert videos that you own or have permission to convert. We do not support or encourage copyright infringement. Users are responsible for complying with copyright laws.
                </div>
            </div>
            
            <div class="faq-item">
                <div class="faq-question" onclick="toggleAnswer(this)">
                    What happens if conversion fails?
                    <span class="toggle-icon">+</span>
                </div>
                <div class="faq-answer">
                    If conversion fails, you'll see an error message with possible solutions. Common issues include corrupted video files, unsupported codecs, or server load. Try a different format or upload a smaller file.
                </div>
            </div>
        </div>
    </div>
    
    <jsp:include page="footer.jsp" />
    
    <script>
        function toggleAnswer(element) {
            const answer = element.nextElementSibling;
            const icon = element.querySelector('.toggle-icon');
            
            answer.classList.toggle('show');
            icon.classList.toggle('rotated');
            
            if (answer.classList.contains('show')) {
                icon.textContent = '×';
            } else {
                icon.textContent = '+';
            }
        }
    </script>
</body>
</html>