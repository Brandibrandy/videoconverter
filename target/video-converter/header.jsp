<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<nav class="site-nav" aria-label="Primary navigation">
    <div class="site-nav-inner">
        <a class="site-brand" href="${pageContext.request.contextPath}/" aria-label="Video Converter home">
            <span class="site-brand-icon" aria-hidden="true">🎥</span>
            <span>Video Converter</span>
        </a>
        <div class="site-nav-links">
            <a href="${pageContext.request.contextPath}/">Home</a>
            <a href="${pageContext.request.contextPath}/about">About</a>
            <a href="${pageContext.request.contextPath}/faq">FAQ</a>
            <a href="${pageContext.request.contextPath}/contact">Contact</a>
        </div>
    </div>
</nav>
<script defer src="${pageContext.request.contextPath}/assets/site-notifications.js"></script>