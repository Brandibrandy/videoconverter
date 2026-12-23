<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<footer class="site-footer">
    <div class="site-footer-grid">
        <div>
            <h2>🎥 Video Converter</h2>
            <p>Upload a video, choose an output format, and download the converted file. No account is needed.</p>
        </div>
        <div>
            <h2>Quick links</h2>
            <ul>
                <li><a href="${pageContext.request.contextPath}/privacy">Privacy policy</a></li>
                <li><a href="${pageContext.request.contextPath}/terms">Terms of service</a></li>
                <li><a href="${pageContext.request.contextPath}/about">About</a></li>
                <li><a href="${pageContext.request.contextPath}/contact">Contact</a></li>
            </ul>
        </div>
        <div>
            <h2>Formats and limits</h2>
            <p>Input: MP4, MOV, AVI, MKV, WEBM, FLV, 3GP, MPG/MPEG, and M4V.</p>
            <p>Output: MP4, MOV, AVI, MKV, GIF, FLV, 3GP, and MPG. Maximum upload: 500 MB.</p>
        </div>
    </div>
    <div class="site-footer-bottom">
        &copy; <%= java.time.Year.now().getValue() %> Video Converter. Powered by FFmpeg.
    </div>
</footer>