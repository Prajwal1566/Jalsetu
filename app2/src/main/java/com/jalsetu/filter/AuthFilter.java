package com.jalsetu.filter;

import com.jalsetu.util.Csrf;
import com.jalsetu.dao.ProfileDAO;
import com.jalsetu.model.User;
import jakarta.servlet.*;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.*;

import java.io.IOException;

/** Resident pages: login required, and every POST must carry the CSRF token. */
@WebFilter(urlPatterns = {"/dashboard", "/profile", "/services", "/complaints"})
public class AuthFilter implements Filter {
    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {
        HttpServletRequest req = (HttpServletRequest) request;
        HttpServletResponse resp = (HttpServletResponse) response;
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("role") == null) {
            com.jalsetu.util.AfterLogin.remember(req);
            resp.sendRedirect(req.getContextPath() + "/login.jsp");
            return;
        }
        User resident;
        try {
            resident = new ProfileDAO().findUser((Integer) session.getAttribute("userId"));
        } catch (Exception e) {
            throw new ServletException("Could not check the signed-in account", e);
        }
        if (resident == null || !resident.isActive()) {
            session.invalidate();
            resp.sendRedirect(req.getContextPath() + "/login.jsp");
            return;
        }
        req.setAttribute("signedInUser", resident);
        Csrf.token(session);
        if ("POST".equalsIgnoreCase(req.getMethod())) {
            req.setCharacterEncoding("UTF-8");                // before any getParameter call
            if (!Csrf.valid(req, session)) {
                resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Invalid request token. Please reload the page and try again.");
                return;
            }
        }
        resp.setHeader("Cache-Control", "no-store");          // back button after logout shows nothing
        chain.doFilter(request, response);
    }
}
