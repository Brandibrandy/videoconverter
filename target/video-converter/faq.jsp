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
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/site.css">
</head>
<body>
    <jsp:include page="header.jsp" />
    
    <div class="container">
        <div class="faq-card">
            <h1>Frequently Asked Questions</h1>
            
            <div class="faq-item">
                <button type="button" class="faq-question" onclick="toggleAnswer(this)" aria-expanded="false" aria-controls="faq-answer-1">
                    What video formats do you support?
                    <span class="toggle-icon" aria-hidden="true">+</span>
                </button>
                <div class="faq-answer" id="faq-answer-1">
                    Video inputs include MP4, MOV, AVI, MKV, WEBM, FLV, 3GP, MPG/MPEG, and M4V. The page offers MP4, MOV, AVI, MKV, WEBM, GIF, FLV, 3GP, and MPG output. GIF is output-only.
                </div>
            </div>
            
            <div class="faq-item">
                <button type="button" class="faq-question" onclick="toggleAnswer(this)" aria-expanded="false" aria-controls="faq-answer-2">
                    Is there a file size limit?
                    <span class="toggle-icon" aria-hidden="true">+</span>
                </button>
                <div class="faq-answer" id="faq-answer-2">
                    The server accepts files up to 500 MB. Files under 25 MB are recommended for a smoother upload and conversion.
                </div>
            </div>
            
            <div class="faq-item">
                <button type="button" class="faq-question" onclick="toggleAnswer(this)" aria-expanded="false" aria-controls="faq-answer-3">
                    How long are my files kept on your server?
                    <span class="toggle-icon" aria-hidden="true">+</span>
                </button>
                <div class="faq-answer" id="faq-answer-3">
                    Files are stored temporarily in your server-side session directory. Use “Clear &amp; Start Over” to remove that session's files. A cleanup routine also removes files older than one hour during later upload activity; it is not a scheduled deletion service.
                </div>
            </div>
            
            <div class="faq-item">
                <button type="button" class="faq-question" onclick="toggleAnswer(this)" aria-expanded="false" aria-controls="faq-answer-4">
                    Is my video private and secure?
                    <span class="toggle-icon" aria-hidden="true">+</span>
                </button>
                <div class="faq-answer" id="faq-answer-4">
                    Videos are uploaded to the server for conversion and stored temporarily in a session-specific directory. Avoid uploading sensitive content unless you are comfortable processing it on this server. Use the clear action to remove the current session's files.
                </div>
            </div>
            
            <div class="faq-item">
                <button type="button" class="faq-question" onclick="toggleAnswer(this)" aria-expanded="false" aria-controls="faq-answer-5">
                    How long does conversion take?
                    <span class="toggle-icon" aria-hidden="true">+</span>
                </button>
                <div class="faq-answer" id="faq-answer-5">
                    It depends on the video and output format. The current conversion service stops a job after 25 seconds, so shorter videos are more likely to finish successfully.
                </div>
            </div>
            
            <div class="faq-item">
                <button type="button" class="faq-question" onclick="toggleAnswer(this)" aria-expanded="false" aria-controls="faq-answer-6">
                    Can I convert copyrighted videos?
                    <span class="toggle-icon" aria-hidden="true">+</span>
                </button>
                <div class="faq-answer" id="faq-answer-6">
                    You should only convert videos that you own or have permission to convert. We do not support or encourage copyright infringement. Users are responsible for complying with copyright laws.
                </div>
            </div>
        </div>
    </div>
    
    <jsp:include page="footer.jsp" />
    
    <script>
        function toggleAnswer(element) {
            const answer = document.getElementById(element.getAttribute('aria-controls'));
            const icon = element.querySelector('.toggle-icon');
            const expanded = element.getAttribute('aria-expanded') === 'true';
            element.setAttribute('aria-expanded', String(!expanded));
            answer.classList.toggle('show', !expanded);
            icon.textContent = expanded ? '+' : '×';
        }
    </script>
</body>
</html>