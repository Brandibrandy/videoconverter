<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<nav class="site-nav" aria-label="Primary navigation">
    <div class="site-nav-inner">
        <a class="site-brand" href="${pageContext.request.contextPath}/" aria-label="Video Converter home">
            <svg class="icon site-brand-icon" aria-hidden="true" focusable="false"><use href="${pageContext.request.contextPath}/assets/icons.svg#video"></use></svg>
            <span>Video Converter</span>
        </a>
        <button type="button" class="site-nav-toggle" aria-label="Open navigation menu" aria-expanded="false" aria-controls="site-nav-links">
            <svg class="icon menu-open-icon" aria-hidden="true" focusable="false"><use href="${pageContext.request.contextPath}/assets/icons.svg#menu"></use></svg>
            <svg class="icon menu-close-icon" aria-hidden="true" focusable="false"><use href="${pageContext.request.contextPath}/assets/icons.svg#close"></use></svg>
        </button>
        <div class="site-nav-links" id="site-nav-links">
            <a href="${pageContext.request.contextPath}/">Home</a>
            <a href="${pageContext.request.contextPath}/about">About</a>
            <a href="${pageContext.request.contextPath}/faq">FAQ</a>
            <a href="${pageContext.request.contextPath}/contact">Contact</a>
        </div>
    </div>
</nav>
<script defer src="${pageContext.request.contextPath}/assets/site-notifications.js"></script>
<script defer src="${pageContext.request.contextPath}/assets/site-navigation.js"></script>