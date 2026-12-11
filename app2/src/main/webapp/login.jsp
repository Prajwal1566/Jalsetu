<%@ page contentType="text/html;charset=UTF-8" %>
<%
    String gid = System.getenv("JALSETU_GOOGLE_CLIENT_ID");
    boolean googleOn = gid != null && !gid.isBlank();
    int port = request.getServerPort();
    String base = request.getScheme() + "://" + request.getServerName() + ((port == 80 || port == 443) ? "" : ":" + port) + request.getContextPath();
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Login | JalSetu</title>
    <%@ include file="/WEB-INF/auth-styles.jspf" %>
    <script src="${pageContext.request.contextPath}/assets/js/appearance.js?v=635cc03bce6e"></script>
    <script src="${pageContext.request.contextPath}/assets/js/app.js?v=f9eb880268e3" defer></script>
    <script src="${pageContext.request.contextPath}/assets/js/vendor/three.min.js" defer></script>
    <script src="${pageContext.request.contextPath}/assets/js/auth3d.js" defer></script>
    <% if (googleOn) { %><script src="https://accounts.google.com/gsi/client" async></script><% } %>
</head>
<body class="auth">

<div class="auth-container">

    <!-- LEFT ARTWORK -->
    <section class="auth-visual">

        <div class="visual-top">
            <a class="auth-home" href="${pageContext.request.contextPath}/" aria-label="JalSetu home">
                <img class="brand-logo" src="${pageContext.request.contextPath}/assets/images/logo.png" width="720" height="227" alt="JalSetu">
            </a>
            <%@ include file="/WEB-INF/theme-toggle.jspf" %>
            <a href="${pageContext.request.contextPath}/register.jsp">Join Us</a>
        </div>

        <div class="visual-art" id="scene3d" data-scene="login">
            <div class="water-fallback" aria-hidden="true">
                <div class="water-orb"></div>
                <div class="water-wave"></div>
                <div class="water-wave wave2"></div>
                <div class="water-drop">💧</div>
            </div>
        </div>

        <div class="visual-bottom">
            <h2>Every Drop.<br> Every Village.</h2>
            <p>
                Connect with your village water services.
                Report problems and stay informed.
            </p>
        </div>

    </section>

    <!-- RIGHT LOGIN PANEL -->
    <section class="auth-form-panel">

        <div class="auth-form">

            <h1>Welcome back</h1>
            <p class="auth-subtitle">Welcome to JalSetu</p>

            <% if (request.getAttribute("error") != null) { %><div class="auth-alert" role="alert" aria-live="assertive">${error}</div><% } %>
            <% if (request.getParameter("registered") != null) { %><div class="auth-alert ok" role="status" aria-live="polite">Registration successful. Please login.</div><% } %>

            <form method="post" action="${pageContext.request.contextPath}/login">

                <div class="form-group">
                    <label for="auth-email">Email</label>
                    <div class="field-control">
                        <svg class="field-icon" viewBox="0 0 24 24" aria-hidden="true"><rect x="2.5" y="5" width="19" height="14" rx="3"/><path d="m4 7 8 6 8-6"/></svg>
                        <input id="auth-email" type="email" name="email" required autocomplete="username">
                    </div>
                </div>

                <div class="form-group">
                    <label for="auth-password">Password</label>
                    <div class="field-control">
                        <svg class="field-icon" viewBox="0 0 24 24" aria-hidden="true"><rect x="5" y="10" width="14" height="11" rx="2.5"/><path d="M8 10V7a4 4 0 0 1 8 0v3m-4 5v2"/></svg>
                        <input id="auth-password" type="password" name="password" required autocomplete="current-password">
                    </div>
                </div>

                <div class="form-options">
                    <a href="${pageContext.request.contextPath}/forgot.jsp">Forgot password?</a>
                </div>

                <div class="divider">or</div>

                <% if (googleOn) { %>
                <div id="g_id_onload" data-client_id="<%= gid %>" data-login_uri="<%= base %>/auth/google" data-ux_mode="redirect" data-auto_prompt="false"></div>
                <div class="g-wrap"><div class="g_id_signin" data-type="standard" data-shape="rectangular" data-theme="filled_blue" data-text="signin_with" data-size="large" data-width="360"></div></div>
                <% } else { %>
                <button type="button" class="google-button" onclick="document.getElementById('g-note').hidden=false">
                    <span>Login with Google</span>
                    <span class="google-icon">G</span>
                </button>
                <p id="g-note" class="auth-alert" role="status" aria-live="polite" hidden>Google login is not switched on yet. The administrator must set JALSETU_GOOGLE_CLIENT_ID (see README).</p>
                <% } %>

                <button type="submit" class="auth-button">
                    Login
                </button>

            </form>

            <div class="auth-switch">
                Don't have an account?
                <a href="${pageContext.request.contextPath}/register.jsp">Sign up</a>
            </div>

            <div class="auth-footer">
                Village Water Complaint & Supply Information System
            </div>

        </div>

    </section>

</div>

</body>
</html>
