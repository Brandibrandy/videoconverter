<!DOCTYPE html>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Privacy Policy - Video Converter</title>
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
        
        .privacy-card {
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
        
        .last-updated {
            color: #999;
            margin-bottom: 30px;
            font-size: 0.9rem;
        }
        
        .section {
            margin: 25px 0;
        }
        
        .section h2 {
            color: #764ba2;
            margin-bottom: 15px;
            font-size: 1.3rem;
        }
        
        .section p {
            color: #666;
            line-height: 1.6;
            margin-bottom: 10px;
        }
        
        .section ul {
            margin-left: 30px;
            color: #666;
            line-height: 1.6;
        }
        
        .section li {
            margin: 8px 0;
        }
        
        @media (max-width: 768px) {
            .privacy-card {
                padding: 30px 20px;
            }
        }
    </style>
</head>
<body>
    <jsp:include page="header.jsp" />
    
    <div class="container">
        <div class="privacy-card">
            <h1>Privacy Policy</h1>
            <div class="last-updated">Last Updated: January 1, 2024</div>
            
            <div class="section">
                <h2>1. Information We Collect</h2>
                <p>We do not collect or store any personal information. The only data processed is the video file you upload, which is:</p>
                <ul>
                    <li>Temporarily stored for conversion processing</li>
                    <li>Automatically deleted after 1 hour or after download</li>
                    <li>Never shared with third parties</li>
                </ul>
            </div>
            
            <div class="section">
                <h2>2. How We Use Your Data</h2>
                <p>Your uploaded video is used solely for the purpose of converting it to your requested format. We do not:</p>
                <ul>
                    <li>Analyze or inspect video content</li>
                    <li>Store videos permanently</li>
                    <li>Share videos with any third party</li>
                    <li>Use videos for any other purpose</li>
                </ul>
            </div>
            
            <div class="section">
                <h2>3. Data Security</h2>
                <p>We implement reasonable security measures to protect your files during the conversion process:</p>
                <ul>
                    <li>Files are stored with random, unguessable names</li>
                    <li>Automatic deletion after 1 hour</li>
                    <li>No permanent storage or backups</li>
                    <li>Secure server environment</li>
                </ul>
            </div>
            
            <div class="section">
                <h2>4. Cookies</h2>
                <p>Our website uses session cookies only for functionality (to track your upload and conversion). These are temporary and deleted when you close your browser. We do not use tracking or analytics cookies.</p>
            </div>
            
            <div class="section">
                <h2>5. Third-Party Services</h2>
                <p>We do not use any third-party analytics, advertising, or tracking services. Your interaction with our site remains completely private.</p>
            </div>
            
            <div class="section">
                <h2>6. Children's Privacy</h2>
                <p>Our service is available to all users, but we do not knowingly collect any information from children under 13. Parents should supervise children's internet usage.</p>
            </div>
            
            <div class="section">
                <h2>7. Changes to This Policy</h2>
                <p>We may update this privacy policy from time to time. Any changes will be posted on this page with an updated revision date.</p>
            </div>
            
            <div class="section">
                <h2>8. Contact Us</h2>
                <p>If you have any questions about this privacy policy, please contact us at <a href="mailto:privacy@videoconverter.com">privacy@videoconverter.com</a></p>
            </div>
        </div>
    </div>
    
    <jsp:include page="footer.jsp" />
</body>
</html>