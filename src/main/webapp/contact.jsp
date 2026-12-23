<!DOCTYPE html>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Contact and Support - Video Converter</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/site.css">
</head>
<body>
    <jsp:include page="header.jsp" />

    <main class="contact-page">
        <article class="contact-card">
            <h1>Contact and support</h1>
            <p>Need help using the converter? The guidance below can help you resolve common issues and reach the right contact for policy questions.</p>

            <section>
                <h2>Help with a conversion</h2>
                <ul>
                    <li>Check the <a href="${pageContext.request.contextPath}/faq">frequently asked questions</a> for supported formats and upload limits.</li>
                    <li>Use a supported video file and choose one of the output formats offered on the home page.</li>
                    <li>If a conversion fails, try a shorter video or a different output format. Do not send private video files when requesting help.</li>
                </ul>
                <p><a href="${pageContext.request.contextPath}/" class="contact-home-link">Return to the converter</a></p>
            </section>

            <section>
                <h2>Privacy and legal questions</h2>
                <p>For privacy questions, email <a href="mailto:privacy@videoconverter.com">privacy@videoconverter.com</a>. For terms-of-service questions, email <a href="mailto:legal@videoconverter.com">legal@videoconverter.com</a>.</p>
            </section>
        </article>
    </main>

    <jsp:include page="footer.jsp" />
</body>
</html>
