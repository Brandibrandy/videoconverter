<!DOCTYPE html>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Contact Us - Video Converter</title>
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
            max-width: 800px;
            margin: 0 auto;
            padding: 40px 20px;
        }
        
        .contact-card {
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
            margin-bottom: 10px;
        }
        
        .subtitle {
            color: #666;
            margin-bottom: 30px;
        }
        
        .contact-info {
            display: grid;
            gap: 20px;
            margin: 30px 0;
        }
        
        .contact-item {
            display: flex;
            align-items: center;
            gap: 15px;
            padding: 15px;
            background: #f8f9ff;
            border-radius: 10px;
        }
        
        .contact-icon {
            font-size: 2rem;
        }
        
        .contact-details h3 {
            color: #667eea;
            margin-bottom: 5px;
        }
        
        .contact-details p {
            color: #666;
        }
        
        .contact-details a {
            color: #764ba2;
            text-decoration: none;
        }
        
        .contact-details a:hover {
            text-decoration: underline;
        }
        
        @media (max-width: 768px) {
            .contact-card {
                padding: 30px 20px;
            }
        }
    </style>
</head>
<body>
    <jsp:include page="header.jsp" />
    
    <div class="container">
        <div class="contact-card">
            <h1>Contact Us</h1>
            <p class="subtitle">Have questions or feedback? We'd love to hear from you!</p>
            
            <div class="contact-info">
                <div class="contact-item">
                    <div class="contact-icon">📧</div>
                    <div class="contact-details">
                        <h3>Email</h3>
                        <p><a href="mailto:support@videoconverter.com">support@videoconverter.com</a></p>
                    </div>
                </div>
                
                <div class="contact-item">
                    <div class="contact-icon">💬</div>
                    <div class="contact-details">
                        <h3>Response Time</h3>
                        <p>We typically respond within 24-48 hours</p>
                    </div>
                </div>
                
                <div class="contact-item">
                    <div class="contact-icon">🐛</div>
                    <div class="contact-details">
                        <h3>Report an Issue</h3>
                        <p>Found a bug? Please include details about the video format and file size</p>
                    </div>
                </div>
                
                <div class="contact-item">
                    <div class="contact-icon">💡</div>
                    <div class="contact-details">
                        <h3>Suggestions</h3>
                        <p>Have ideas for new features? We're always listening!</p>
                    </div>
                </div>
            </div>
        </div>
    </div>
    
    <jsp:include page="footer.jsp" />
</body>
</html>