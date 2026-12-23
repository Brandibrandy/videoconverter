<!DOCTYPE html>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    Object statusAttribute = request.getAttribute("javax.servlet.error.status_code");
    int statusCode = statusAttribute instanceof Number ? ((Number) statusAttribute).intValue() : response.getStatus();
    if (statusCode < 400) {
        statusCode = HttpServletResponse.SC_INTERNAL_SERVER_ERROR;
    }
    response.setStatus(statusCode);

    String errorTitle;
    String errorMessage;
    String suggestion;
    switch (statusCode) {
        case 400:
            errorTitle = "That request could not be completed";
            errorMessage = "The information sent with this request was incomplete or invalid.";
            suggestion = "Return to the converter and check your selected video and output format.";
            break;
        case 403:
            errorTitle = "This action is not available";
            errorMessage = "You do not have permission to access this page.";
            suggestion = "Return to the home page and try an available action.";
            break;
        case 404:
            errorTitle = "We could not find that page";
            errorMessage = "The address may be outdated, or the page may have moved.";
            suggestion = "Check the address or return to the converter.";
            break;
        case 405:
            errorTitle = "That action is not supported";
            errorMessage = "This page does not support the request method that was used.";
            suggestion = "Return to the home page and continue from there.";
            break;
        case 413:
            errorTitle = "This video is too large";
            errorMessage = "The upload limit is 2 GB.";
            suggestion = "Choose a smaller video and try again.";
            break;
        default:
            statusCode = HttpServletResponse.SC_INTERNAL_SERVER_ERROR;
            response.setStatus(statusCode);
            errorTitle = "Something went wrong";
            errorMessage = "We could not complete that request. No additional system details are available here.";
            suggestion = "Return to the converter and try again. If the problem continues, try a different video.";
            break;
    }
%>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><%= errorTitle %> - Video Converter</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/site.css">
    <style>
        .error-page { max-width: 760px; margin: 0 auto; padding: clamp(24px, 6vw, 56px) 18px; }
        .error-card { padding: clamp(24px, 6vw, 48px); border-radius: 22px; text-align: center; }
        .error-icon { margin-bottom: 12px; color: #a52c2c; }
        .error-card h1 { margin: 0 0 12px; color: #8d2925; font-size: clamp(1.5rem, 5vw, 2rem); }
        .error-code { margin: 0 0 18px; color: #46584f; font-weight: 700; }
        .error-description { margin: 12px 0; color: #344a3f; font-size: 1.05rem; }
        .error-suggestion { margin: 8px 0 24px; color: #46584f; }
        .button-group { display: flex; justify-content: center; gap: 12px; flex-wrap: wrap; }
        .button-group .btn { min-width: 180px; }
        .btn-secondary { color: #213b2e; background: #e8eee8; }
        .btn-secondary:hover { background: #dce7dd; }
        @media (max-width: 480px) { .button-group { flex-direction: column; } .button-group .btn { width: 100%; } }
    </style>
</head>
<body>
    <jsp:include page="header.jsp" />

    <main class="error-page">
        <section class="error-card">
            <div class="error-icon" aria-hidden="true"><svg class="icon icon-large" focusable="false"><use href="${pageContext.request.contextPath}/assets/icons.svg#alert"></use></svg></div>
            <h1><%= errorTitle %></h1>
            <p class="error-code">Error <%= statusCode %></p>
            <p class="error-description"><%= errorMessage %></p>
            <p class="error-suggestion"><%= suggestion %></p>
            <div class="button-group">
                <a href="${pageContext.request.contextPath}/" class="btn btn-primary">Return to converter</a>
                <button type="button" class="btn btn-secondary" onclick="clearAndRetry()">Clear session and try again</button>
            </div>
        </section>
    </main>

    <jsp:include page="footer.jsp" />

    <script>
        async function clearAndRetry() {
            const button = document.querySelector('.btn-secondary');
            button.disabled = true;
            try {
                const response = await fetch('${pageContext.request.contextPath}/clear', { method: 'POST' });
                if (!response.ok) throw new Error('Session could not be cleared.');
                window.location.href = '${pageContext.request.contextPath}/';
            } catch (error) {
                button.disabled = false;
                if (window.showAppNotification) {
                    window.showAppNotification('We could not clear this session. You can still return home and try again.', 'error');
                }
            }
        }
    </script>
</body>
</html>
