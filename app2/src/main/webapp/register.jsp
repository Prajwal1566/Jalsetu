<%@ page contentType="text/html;charset=UTF-8" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Register | JalSetu</title>
    <%@ include file="/WEB-INF/auth-styles.jspf" %>
    <script src="${pageContext.request.contextPath}/assets/js/appearance.js?v=635cc03bce6e"></script>
    <script src="${pageContext.request.contextPath}/assets/js/app.js?v=f9eb880268e3" defer></script>
    <script src="${pageContext.request.contextPath}/assets/js/vendor/three.min.js" defer></script>
    <script src="${pageContext.request.contextPath}/assets/js/auth3d.js" defer></script>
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
            <a href="${pageContext.request.contextPath}/login.jsp">Login</a>
        </div>

        <div class="visual-art" id="scene3d" data-scene="register">
            <div class="water-fallback" aria-hidden="true">
                <div class="water-orb"></div>
                <div class="water-wave"></div>
                <div class="water-wave wave2"></div>
                <div class="water-drop">💧</div>
            </div>
        </div>

        <div class="visual-bottom">
            <h2>Join the Community.</h2>
            <p>
                Be part of a better water service system.
                Connect, report and stay informed.
            </p>
        </div>

    </section>

    <!-- RIGHT REGISTER PANEL -->
    <section class="auth-form-panel">

        <div class="auth-form register-form">

            <h1>Create account</h1>
            <p class="auth-subtitle">Join the JalSetu community</p>

            <% if (request.getAttribute("error") != null) { %><div class="auth-alert" role="alert" aria-live="assertive">${error}</div><% } %>
            <% if (request.getParameter("registered") != null) { %><div class="auth-alert ok" role="status" aria-live="polite">Registration successful. Please login.</div><% } %>

            <form method="post" action="${pageContext.request.contextPath}/register">

                <div class="form-group">
                    <label for="auth-name">Full name</label>
                    <div class="field-control">
                        <svg class="field-icon" viewBox="0 0 24 24" aria-hidden="true"><circle cx="12" cy="8" r="3.5"/><path d="M4.5 20v-1a6 6 0 0 1 6-6h3a6 6 0 0 1 6 6v1"/></svg>
                        <input id="auth-name" type="text" name="name" required autocomplete="name">
                    </div>
                </div>

                <div class="form-group">
                    <label for="auth-email">Email</label>
                    <div class="field-control">
                        <svg class="field-icon" viewBox="0 0 24 24" aria-hidden="true"><rect x="2.5" y="5" width="19" height="14" rx="3"/><path d="m4 7 8 6 8-6"/></svg>
                        <input id="auth-email" type="email" name="email" required autocomplete="email">
                    </div>
                </div>

                <div class="form-group">
                    <label for="auth-phone">Phone number</label>
                    <div class="field-control">
                        <svg class="field-icon" viewBox="0 0 24 24" aria-hidden="true"><rect x="7" y="2.5" width="10" height="19" rx="2.5"/><path d="M11 18h2"/></svg>
                        <input id="auth-phone" type="tel" name="phone" required autocomplete="tel">
                    </div>
                </div>

                <div class="form-group">
                    <label for="auth-password">Password</label>
                    <div class="field-control">
                        <svg class="field-icon" viewBox="0 0 24 24" aria-hidden="true"><rect x="5" y="10" width="14" height="11" rx="2.5"/><path d="M8 10V7a4 4 0 0 1 8 0v3m-4 5v2"/></svg>
                        <input id="auth-password" type="password" name="password" required autocomplete="new-password" aria-describedby="password-strength">
                    </div>
                    <div class="password-meter" id="password-meter" hidden>
                        <meter id="password-score" min="0" max="4" value="0" aria-label="Password strength"></meter>
                        <p id="password-strength" aria-live="polite"></p>
                    </div>
                </div>

                <div class="form-group">
                    <label for="auth-confirmPassword">Confirm password</label>
                    <div class="field-control">
                        <svg class="field-icon" viewBox="0 0 24 24" aria-hidden="true"><rect x="5" y="10" width="14" height="11" rx="2.5"/><path d="M8 10V7a4 4 0 0 1 8 0v3m-4 5v2"/></svg>
                        <input id="auth-confirmPassword" type="password" name="confirmPassword" required autocomplete="new-password" aria-describedby="password-match">
                    </div>
                    <p class="password-match" id="password-match" aria-live="polite"></p>
                </div>

                <button type="submit" class="auth-button">
                    Create Account
                </button>

            </form>

            <div class="auth-switch">
                Already have an account?
                <a href="${pageContext.request.contextPath}/login.jsp">Login</a>
            </div>

            <div class="auth-footer">
                Village Water Complaint & Supply Information System
            </div>

        </div>

    </section>

</div>

</body>
</html>
