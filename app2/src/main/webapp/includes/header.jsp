<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    String ctx = request.getContextPath();
    request.setAttribute("ctx", ctx);
    String active = request.getParameter("active");
    String role = (String) session.getAttribute("role");      // "RESIDENT", "ADMIN" or null
    String userName = (String) session.getAttribute("userName");
    boolean loggedIn = role != null;
    boolean isAdmin = "ADMIN".equals(role);
    boolean svcActive = "services".equals(active) || "schedule".equals(active);
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><%= com.jalsetu.util.Html.esc(request.getParameter("title") == null ? "JalSetu" : request.getParameter("title")) %> | JalSetu</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link rel="preload" as="style" href="https://fonts.googleapis.com/css2?family=Bricolage+Grotesque:opsz,wght@12..96,300;12..96,600;12..96,800&family=Hind:wght@400;500;600&display=swap" onload="this.onload=null;this.rel='stylesheet'">
    <noscript><link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Bricolage+Grotesque:opsz,wght@12..96,300;12..96,600;12..96,800&family=Hind:wght@400;500;600&display=swap"></noscript>
    <link rel="stylesheet" href="${ctx}/assets/css/style.css">
    <link rel="stylesheet" href="${ctx}/assets/css/ui.css">
    <script>
        (function () {
            var t = localStorage.getItem('jalsetu_theme');
            if (!t) t = window.matchMedia && window.matchMedia('(prefers-color-scheme: dark)').matches ? 'dark' : 'light';
            document.documentElement.setAttribute('data-theme', t);
        })();
    </script>
    <script src="${ctx}/assets/js/app.js" defer></script>
    <% String css = request.getParameter("css"); if (css != null && css.matches("[a-z-]+")) { %>
    <link rel="stylesheet" href="${ctx}/assets/css/palette.css">
    <link rel="stylesheet" href="${ctx}/assets/css/<%= css %>.css">
    <% } %>
</head>
<body>
<svg width="0" height="0" style="position:absolute" aria-hidden="true">
    <defs>
        <symbol id="i-drop" viewBox="0 0 24 24"><path d="M12 2.5C9 7 5.5 10.5 5.5 14.5a6.5 6.5 0 0 0 13 0C18.5 10.5 15 7 12 2.5z" fill="currentColor"/></symbol>
        <symbol id="i-home" viewBox="0 0 24 24"><path d="M12 3 2 12h3v8h5v-6h4v6h5v-8h3z" fill="currentColor"/></symbol>
        <symbol id="i-info" viewBox="0 0 24 24"><g fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><circle cx="12" cy="12" r="9"/><path d="M12 11v6M12 7.5v.01"/></g></symbol>
        <symbol id="i-gear" viewBox="0 0 24 24"><g fill="none" stroke="currentColor" stroke-width="2" stroke-linejoin="round"><circle cx="12" cy="12" r="3"/><path d="M12 2.5l1.6 2.4 2.8-.6.6 2.8 2.4 1.6-1.2 2.6 1.2 2.6-2.4 1.6-.6 2.8-2.8-.6L12 21.5l-1.6-2.4-2.8.6-.6-2.8-2.4-1.6L5.8 12 4.6 9.4 7 7.8l.6-2.8 2.8.6z"/></g></symbol>
        <symbol id="i-search" viewBox="0 0 24 24"><g fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round"><circle cx="10.5" cy="10.5" r="6.5"/><path d="m16 16 5 5"/></g></symbol>
        <symbol id="i-user" viewBox="0 0 24 24"><g fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><circle cx="12" cy="8" r="4"/><path d="M4 21c0-4.5 3.6-7 8-7s8 2.5 8 7"/></g></symbol>
        <symbol id="i-userplus" viewBox="0 0 24 24"><g fill="currentColor"><circle cx="9" cy="8" r="4"/><path d="M1.5 21c0-4.4 3.4-7 7.5-7s7.5 2.6 7.5 7z"/><path d="M19 5v6M16 8h6" stroke="currentColor" stroke-width="2" stroke-linecap="round"/></g></symbol>
        <symbol id="i-horn" viewBox="0 0 24 24"><path d="M3 10v4h3l9 5V5L6 10zM18 9.5a4 4 0 0 1 0 5" fill="currentColor" stroke="currentColor" stroke-width="1.6" stroke-linecap="round"/></symbol>
        <symbol id="i-pin" viewBox="0 0 24 24"><path d="M12 22s7-6.2 7-12a7 7 0 0 0-14 0c0 5.8 7 12 7 12z" fill="currentColor"/><circle cx="12" cy="10" r="2.6" fill="#fff"/></symbol>
        <symbol id="i-cal" viewBox="0 0 24 24"><g fill="currentColor"><rect x="3" y="5" width="18" height="16" rx="3"/><rect x="7" y="2" width="2.2" height="5" rx="1"/><rect x="14.8" y="2" width="2.2" height="5" rx="1"/></g><g fill="#fff"><rect x="6.5" y="11" width="2.6" height="2.4" rx=".6"/><rect x="10.7" y="11" width="2.6" height="2.4" rx=".6"/><rect x="14.9" y="11" width="2.6" height="2.4" rx=".6"/><rect x="6.5" y="15.4" width="2.6" height="2.4" rx=".6"/><rect x="10.7" y="15.4" width="2.6" height="2.4" rx=".6"/></g></symbol>
        <symbol id="i-shield" viewBox="0 0 24 24"><g fill="none" stroke="currentColor" stroke-width="2" stroke-linejoin="round" stroke-linecap="round"><path d="M12 2.5 4 5.5v6c0 5 3.4 8.4 8 10 4.6-1.6 8-5 8-10v-6z"/><path d="m8.5 12 2.5 2.5 4.5-5"/></g></symbol>
        <symbol id="i-arrow" viewBox="0 0 24 24"><path d="M5 12h14m-6-6 6 6-6 6" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"/></symbol>
        <symbol id="i-chev" viewBox="0 0 24 24"><path d="m6 9 6 6 6-6" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"/></symbol>
        <symbol id="i-sun" viewBox="0 0 24 24"><g fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><circle cx="12" cy="12" r="4"/><path d="M12 2v2M12 20v2M4.93 4.93l1.41 1.41M17.66 17.66l1.41 1.41M2 12h2M20 12h2M4.93 19.07l1.41-1.41M17.66 6.34l1.41-1.41"/></g></symbol>
        <symbol id="i-moon" viewBox="0 0 24 24"><path d="M21 12.79A9 9 0 1 1 11.21 3 7 7 0 0 0 21 12.79z" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/></symbol>
    </defs>
</svg>

<nav class="nav">
    <input type="checkbox" id="menu-toggle" class="menu-toggle" aria-label="Toggle menu" aria-controls="main-navigation">
    <a class="brand" href="${ctx}/<%= loggedIn ? (isAdmin ? "admin/dashboard" : "dashboard") : "index.jsp" %>" aria-label="JalSetu home">
        <% if (application.getResource("/assets/images/logo.png") != null) { %>
        <img class="brand-logo" src="${ctx}/assets/images/logo.png" alt="">
        <% } else { %><svg class="brand-logo" aria-hidden="true"><use href="#i-drop"/></svg><% } %>
        <span class="brand-text">
            <strong>Jal<span>Setu</span></strong>
            <small>Connect &bull; Report &bull; Resolve</small>
        </span>
    </a>
    <label class="burger" for="menu-toggle" aria-label="Open menu"><span></span><span></span><span></span></label>
    <ul class="nav-links" id="main-navigation">
<% if (isAdmin) { %>
        <li><a class="<%= "admin".equals(active) ? "active" : "" %>" href="${ctx}/admin/dashboard"><svg class="ic"><use href="#i-home"/></svg>Home</a></li>
        <li><a class="<%= "manage".equals(active) ? "active" : "" %>" href="${ctx}/admin/complaints"><svg class="ic"><use href="#i-gear"/></svg>Manage</a></li>
<% } else { %>
        <li><a class="<%= ("home".equals(active) || "dashboard".equals(active)) ? "active" : "" %>" href="${ctx}/<%= loggedIn ? "dashboard" : "index.jsp" %>"><svg class="ic"><use href="#i-home"/></svg>Home</a></li>
        <li><a class="<%= "about".equals(active) ? "active" : "" %>" href="${ctx}/about.jsp"><svg class="ic"><use href="#i-info"/></svg>About</a></li>
        <li class="has-sub">
            <span class="nav-parent <%= svcActive ? "active" : "" %>" tabindex="0"><svg class="ic"><use href="#i-gear"/></svg>Services<svg class="ic sm"><use href="#i-chev"/></svg></span>
            <ul class="sub-menu">
                <li><a href="${ctx}/services"><svg class="ic"><use href="#i-horn"/></svg>Report Issue</a></li>
                <li><a href="${ctx}/schedule"><svg class="ic"><use href="#i-cal"/></svg>Water Schedule</a></li>
            </ul>
        </li>
        <li><a class="<%= "complaints".equals(active) ? "active" : "" %>" href="${ctx}/complaints"><svg class="ic"><use href="#i-search"/></svg><%= loggedIn ? "My Complaints" : "Track Complaint" %></a></li>
<%   if (!loggedIn) { %>
        <li><a class="<%= "login".equals(active) ? "active" : "" %>" href="${ctx}/login.jsp"><svg class="ic"><use href="#i-user"/></svg>Login</a></li>
<%   } else { %>
        <li><a class="<%= "profile".equals(active) ? "active" : "" %>" href="${ctx}/profile"><svg class="ic"><use href="#i-user"/></svg>Profile</a></li>
<%   } %>
<% } %>
    </ul>
    <div class="nav-actions">
        <button type="button" class="theme-btn" id="theme-toggle" aria-label="Toggle dark mode" title="Toggle dark mode">
            <svg class="ic sun"><use href="#i-sun"/></svg>
            <svg class="ic moon"><use href="#i-moon"/></svg>
        </button>
        <% if (!loggedIn) { %>
        <a class="btn btn-primary" href="${ctx}/register.jsp"><svg class="ic"><use href="#i-userplus"/></svg>Register</a>
        <% } else { %>
        <a class="btn btn-outline" href="${ctx}/logout">Logout (<%= com.jalsetu.util.Html.esc(userName) %>)</a>
        <% } %>
    </div>
</nav>
