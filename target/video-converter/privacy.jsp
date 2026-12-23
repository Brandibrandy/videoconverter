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
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/site.css">
</head>
<body>
    <jsp:include page="header.jsp" />
    
    <div class="container">
        <div class="privacy-card">
            <h1>Privacy Policy</h1>
            <div class="last-updated">Last Updated: January 1, 2025</div>
            
            <div class="section">
                <h2>1. Information We Collect</h2>
                <p>To provide conversions, the application processes the video you upload and maintains session data needed to associate the upload with its conversion. Files are stored temporarily in a per-session directory on the server.</p>
                <ul>
                    <li>Use “Clear &amp; Start Over” to remove files for the current session.</li>
                    <li>A cleanup routine removes files older than one hour during later upload activity; this is not a scheduled deletion service.</li>
                    <li>Downloading a converted file does not itself remove the stored file from the temporary directory.</li>
                </ul>
            </div>
            
            <div class="section">
                <h2>2. How We Use Your Data</h2>
                <p>The uploaded video is used by the application to perform the requested conversion. Do not upload sensitive content unless you are comfortable processing it on this server.</p>
                <ul>
                    <li>Files are kept in temporary server-side storage associated with your session.</li>
                    <li>The application does not require an account or a database.</li>
                </ul>
            </div>
            
            <div class="section">
                <h2>3. Data Security</h2>
                <p>Files are handled by the web application and FFmpeg on the server. Review your deployment's access controls and server logging configuration before using this service with private material.</p>
                <ul>
                    <li>Files are stored under a per-session directory using generated filenames.</li>
                    <li>Use the clear action to remove files belonging to your current session.</li>
                </ul>
            </div>
            
            <div class="section">
                <h2>4. Cookies</h2>
                <p>The application uses a Tomcat session cookie to associate your current upload and conversion with your browser session. The server session timeout is set to 30 minutes; browser handling of session cookies can vary.</p>
            </div>
            
            <div class="section">
                <h2>5. Third-Party Services</h2>
                <p>The application source does not include analytics or advertising integrations. Your hosting provider may have separate access logging or data-handling practices; review the policies for your deployment.</p>
            </div>
            
            <div class="section">
                <h2>6. Contact Us</h2>
                <p>If you have any questions about this privacy policy, please contact us at <a href="mailto:privacy@videoconverter.com">privacy@videoconverter.com</a></p>
            </div>
        </div>
    </div>
    
    <jsp:include page="footer.jsp" />
</body>
</html>