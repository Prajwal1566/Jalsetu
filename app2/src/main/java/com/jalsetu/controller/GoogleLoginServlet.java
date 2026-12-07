package com.jalsetu.controller;

import com.jalsetu.dao.UserDAO;
import com.jalsetu.model.User;
import com.jalsetu.util.AfterLogin;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.Cookie;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.net.URI;
import java.net.URLEncoder;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.nio.charset.StandardCharsets;
import java.time.Duration;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/**
 * "Login with Google". Google shows its own account + password screen; JalSetu only receives a signed ID token.
 * The token is checked with Google, then the resident is logged in (an account is created on first sign-in).
 * Needs the environment variable JALSETU_GOOGLE_CLIENT_ID (see README).
 */
@WebServlet("/auth/google")
public class GoogleLoginServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        resp.sendRedirect(req.getContextPath() + "/login.jsp");
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        String clientId = System.getenv("JALSETU_GOOGLE_CLIENT_ID");
        String credential = req.getParameter("credential");
        if (clientId == null || clientId.isBlank() || credential == null || credential.isBlank() || !csrfOk(req)) {
            fail(req, resp, "Google sign-in failed. Please try again.");
            return;
        }
        try {
            HttpRequest check = HttpRequest.newBuilder(URI.create("https://oauth2.googleapis.com/tokeninfo?id_token="
                    + URLEncoder.encode(credential, StandardCharsets.UTF_8))).timeout(Duration.ofSeconds(10)).GET().build();
            HttpResponse<String> r = HttpClient.newHttpClient().send(check, HttpResponse.BodyHandlers.ofString());
            String json = r.body();
            String iss = field(json, "iss");
            boolean ok = r.statusCode() == 200
                    && clientId.equals(field(json, "aud"))
                    && ("accounts.google.com".equals(iss) || "https://accounts.google.com".equals(iss))
                    && "true".equals(field(json, "email_verified"))
                    && parseLong(field(json, "exp")) > System.currentTimeMillis() / 1000;
            String email = field(json, "email");
            if (!ok || email == null || email.isBlank()) {
                fail(req, resp, "Google sign-in failed. Please try again.");
                return;
            }
            email = email.toLowerCase();
            UserDAO dao = new UserDAO();
            User user = dao.findByEmail(email);
            if (user == null) user = dao.registerGoogle(field(json, "name"), email);
            if (user == null || !user.isActive()) {
                fail(req, resp, "This account is not active. Contact your village water office.");
                return;
            }
            AfterLogin.start(req, resp, user);
        } catch (Exception e) {
            getServletContext().log("Google login failed", e);
            fail(req, resp, "Google sign-in failed. Please try again.");
        }
    }

    /** Google's redirect mode sends the same random value in a cookie and in the form body. */
    private static boolean csrfOk(HttpServletRequest req) {
        String body = req.getParameter("g_csrf_token");
        if (body == null || body.isBlank() || req.getCookies() == null) return false;
        for (Cookie c : req.getCookies()) if ("g_csrf_token".equals(c.getName()) && body.equals(c.getValue())) return true;
        return false;
    }

    private static void fail(HttpServletRequest req, HttpServletResponse resp, String msg) throws ServletException, IOException {
        req.setAttribute("error", msg);
        req.getRequestDispatcher("/login.jsp").forward(req, resp);
    }

    private static String field(String json, String key) {
        Matcher m = Pattern.compile("\"" + Pattern.quote(key) + "\"\\s*:\\s*\"?([^\",}]*)\"?").matcher(json == null ? "" : json);
        return m.find() ? m.group(1) : null;
    }

    private static long parseLong(String s) {
        try { return Long.parseLong(s); } catch (Exception e) { return 0; }
    }
}
