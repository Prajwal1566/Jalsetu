package com.jalsetu.util;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpSession;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.SecureRandom;
import java.util.Base64;

/** One random token per session. Forms send it back as the hidden field "csrf". */
public class Csrf {
    private static final SecureRandom RANDOM = new SecureRandom();

    public static String token(HttpSession session) {
        String t = (String) session.getAttribute("csrf");
        if (t == null) {
            byte[] b = new byte[24];
            RANDOM.nextBytes(b);
            t = Base64.getUrlEncoder().withoutPadding().encodeToString(b);
            session.setAttribute("csrf", t);
        }
        return t;
    }

    public static boolean valid(HttpServletRequest req, HttpSession session) {
        String sent = req.getParameter("csrf");
        if (sent == null) return false;
        return MessageDigest.isEqual(token(session).getBytes(StandardCharsets.UTF_8), sent.getBytes(StandardCharsets.UTF_8));
    }
}
