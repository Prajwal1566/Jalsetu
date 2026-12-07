package com.jalsetu.util;

import com.jalsetu.model.User;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.util.Set;

/** Starts the logged-in session and sends the person to the page they originally asked for. */
public class AfterLogin {

    private static final Set<String> RETURN_TO = Set.of("/dashboard", "/profile", "/services", "/complaints");

    private AfterLogin() {}

    /** Called by the login filter: remember which resident page was asked for before the redirect to login. */
    public static void remember(HttpServletRequest req) {
        String path = req.getServletPath();
        if ("GET".equalsIgnoreCase(req.getMethod()) && RETURN_TO.contains(path)) {
            req.getSession(true).setAttribute("next", path);
        }
    }

    public static void start(HttpServletRequest req, HttpServletResponse resp, User user) throws IOException {
        HttpSession old = req.getSession(false);
        String next = null;
        if (old != null) {
            next = (String) old.getAttribute("next");
            old.invalidate();                                   // new session id after login
        }
        HttpSession session = req.getSession(true);
        session.setAttribute("userId", user.getId());
        session.setAttribute("userName", user.getFullName());
        session.setAttribute("role", user.getRole());
        session.setMaxInactiveInterval(30 * 60);
        String dest = user.isAdmin() ? "/admin/dashboard"
                : (next != null && RETURN_TO.contains(next) ? next : "/dashboard");
        resp.sendRedirect(req.getContextPath() + dest);
    }
}
