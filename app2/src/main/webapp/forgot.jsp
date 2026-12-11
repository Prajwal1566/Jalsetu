<%@ page contentType="text/html;charset=UTF-8" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Forgot password | JalSetu</title>
    <%@ include file="/WEB-INF/auth-styles.jspf" %>
    <script src="${pageContext.request.contextPath}/assets/js/appearance.js?v=635cc03bce6e"></script>
    <script src="${pageContext.request.contextPath}/assets/js/app.js?v=f9eb880268e3" defer></script>
    <script src="${pageContext.request.contextPath}/assets/js/vendor/three.min.js" defer></script>
    <script src="${pageContext.request.contextPath}/assets/js/auth3d.js" defer></script>
</head>
<body class="auth">
<div class="auth-container">

    <section class="auth-visual">
        <div class="visual-top">
            <a class="auth-home" href="${pageContext.request.contextPath}/" aria-label="JalSetu home">
                <img class="brand-logo" src="${pageContext.request.contextPath}/assets/images/logo.png" width="720" height="227" alt="JalSetu">
            </a>
            <%@ include file="/WEB-INF/theme-toggle.jspf" %>
            <a href="${pageContext.request.contextPath}/login.jsp">Login</a>
        </div>
        <div class="visual-art" id="scene3d" data-scene="forgot">
            <div class="water-fallback" aria-hidden="true">
                <div class="water-orb"></div>
                <div class="water-wave"></div>
                <div class="water-wave wave2"></div>
            </div>
        </div>
        <div class="visual-bottom">
            <h2>Every Drop.<br> Every Village.</h2>
            <p>Connect with your village water services. Report problems and stay informed.</p>
        </div>
    </section>

    <section class="auth-form-panel">
        <div class="auth-form">
            <h1>Forgot password?</h1>
            <p class="auth-subtitle">Your water office can reset it for you</p>

            <p class="reset-note">Contact your village water office and tell them the email you registered with. An administrator will give you a temporary password. Log in with it, then open Profile and choose a new password.</p>

            <% if (request.getAttribute("error") != null) { %><div class="auth-alert" role="alert" aria-live="assertive">${error}</div><% } %>
            <% if (request.getAttribute("sent") != null) { %><div class="auth-alert ok" role="status" aria-live="polite">If this email belongs to an active resident, the water office can now see your reset request. Contact the office to collect your temporary password.</div><% } %>

            <form method="post" action="${pageContext.request.contextPath}/forgot">
                <div class="form-group">
                    <label for="auth-email">Your registered email</label>
                    <div class="field-control">
                        <svg class="field-icon" viewBox="0 0 24 24" aria-hidden="true"><rect x="2.5" y="5" width="19" height="14" rx="3"/><path d="m4 7 8 6 8-6"/></svg>
                        <input id="auth-email" type="email" name="email" required autocomplete="username">
                    </div>
                </div>
                <button type="submit" class="auth-button">Request password</button>
            </form>

            <a class="auth-button ghost" href="${pageContext.request.contextPath}/login.jsp">Back to login</a>

            <div class="auth-switch">
                Don't have an account?
                <a href="${pageContext.request.contextPath}/register.jsp">Sign up</a>
            </div>
            <div class="auth-footer">Village Water Complaint &amp; Supply Information System</div>
        </div>
    </section>

</div>
</body>
</html>
