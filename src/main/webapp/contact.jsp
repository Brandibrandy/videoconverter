<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<nav style="background: rgba(255,255,255,0.95); box-shadow: 0 2px 10px rgba(0,0,0,0.1); position: sticky; top: 0; z-index: 1000;">
    <div style="max-width: 1200px; margin: 0 auto; padding: 15px 20px; display: flex; justify-content: space-between; align-items: center; flex-wrap: wrap;">
        <div style="display: flex; align-items: center; gap: 10px;">
            <span style="font-size: 1.8rem;">🎥</span>
            <a href="${pageContext.request.contextPath}/" style="text-decoration: none;">
                <span style="font-size: 1.5rem; font-weight: bold; background: linear-gradient(135deg, #667eea 0%, #764ba2 100%); -webkit-background-clip: text; -webkit-text-fill-color: transparent; background-clip: text;">
                    Video Converter
                </span>
            </a>
        </div>
        <div style="display: flex; gap: 20px; flex-wrap: wrap;">
            <a href="${pageContext.request.contextPath}/" style="text-decoration: none; color: #666; transition: color 0.3s;" onmouseover="this.style.color='#667eea'" onmouseout="this.style.color='#666'">Home</a>
            <a href="${pageContext.request.contextPath}/about" style="text-decoration: none; color: #666; transition: color 0.3s;" onmouseover="this.style.color='#667eea'" onmouseout="this.style.color='#666'">About</a>
            <a href="${pageContext.request.contextPath}/faq" style="text-decoration: none; color: #666; transition: color 0.3s;" onmouseover="this.style.color='#667eea'" onmouseout="this.style.color='#666'">FAQ</a>
            <a href="${pageContext.request.contextPath}/contact" style="text-decoration: none; color: #666; transition: color 0.3s;" onmouseover="this.style.color='#667eea'" onmouseout="this.style.color='#666'">Contact</a>
        </div>
    </div>
</nav>