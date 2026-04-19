<!DOCTYPE html>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Terms of Service - Video Converter</title>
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
        
        .terms-card {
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
        
        .effective-date {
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
            .terms-card {
                padding: 30px 20px;
            }
        }
    </style>
</head>
<body>
    <jsp:include page="header.jsp" />
    
    <div class="container">
        <div class="terms-card">
            <h1>Terms of Service</h1>
            <div class="effective-date">Effective Date: January 1, 2024</div>
            
            <div class="section">
                <h2>1. Acceptance of Terms</h2>
                <p>By using Video Converter ("the Service"), you agree to be bound by these Terms of Service. If you do not agree to these terms, please do not use the Service.</p>
            </div>
            
            <div class="section">
                <h2>2. Description of Service</h2>
                <p>Video Converter provides online video format conversion tools. Users can upload video files, convert them to different formats, and download the converted files. The Service is provided "as is" and may be subject to limitations including file size, conversion time, and available formats.</p>
            </div>
            
            <div class="section">
                <h2>3. User Responsibilities</h2>
                <p>You agree to:</p>
                <ul>
                    <li>Only upload videos that you own or have permission to convert</li>
                    <li>Not upload any illegal, copyrighted, or malicious content</li>
                    <li>Not attempt to bypass file size or format limitations</li>
                    <li>Not use the Service for any unlawful purpose</li>
                    <li>Not upload viruses, malware, or harmful code</li>
                </ul>
            </div>
            
            <div class="section">
                <h2>4. Copyright and Intellectual Property</h2>
                <p>You retain all ownership rights to your original videos. We claim no intellectual property rights over your content. However, you must have proper authorization to convert and use any video you upload. We reserve the right to refuse service to anyone violating copyright laws.</p>
            </div>
            
            <div class="section">
                <h2>5. File Storage and Deletion</h2>
                <p>Uploaded files are temporarily stored for processing and automatically deleted within 1 hour. We are not responsible for any data loss. Do not upload files that you cannot afford to lose.</p>
            </div>
            
            <div class="section">
                <h2>6. Service Limitations</h2>
                <p>We reserve the right to:</p>
                <ul>
                    <li>Limit file sizes and conversion times</li>
                    <li>Modify or discontinue features</li>
                    <li>Restrict access to the Service</li>
                    <li>Remove content that violates these terms</li>
                </ul>
            </div>
            
            <div class="section">
                <h2>7. Disclaimer of Warranties</h2>
                <p>The Service is provided "as is" without warranties of any kind. We do not guarantee that conversions will be error-free, that files will not be corrupted, or that the Service will be uninterrupted.</p>
            </div>
            
            <div class="section">
                <h2>8. Limitation of Liability</h2>
                <p>To the maximum extent permitted by law, we shall not be liable for any indirect, incidental, special, consequential, or punitive damages arising from your use of the Service.</p>
            </div>
            
            <div class="section">
                <h2>9. Changes to Terms</h2>
                <p>We may modify these terms at any time. Continued use of the Service after changes constitutes acceptance of the new terms.</p>
            </div>
            
            <div class="section">
                <h2>10. Contact Information</h2>
                <p>For questions about these Terms of Service, please contact us at <a href="mailto:legal@videoconverter.com">legal@videoconverter.com</a></p>
            </div>
        </div>
    </div>
    
    <jsp:include page="footer.jsp" />
</body>
</html>