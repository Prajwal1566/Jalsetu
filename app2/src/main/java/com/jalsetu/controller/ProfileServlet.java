package com.jalsetu.controller;

import com.jalsetu.dao.ProfileDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;

@WebServlet("/profile")
public class ProfileServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        show(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        HttpSession session = req.getSession();
        int userId = (Integer) session.getAttribute("userId");
        String action = req.getParameter("action");
        ProfileDAO dao = new ProfileDAO();
        try {
            if ("update".equals(action)) {
                String name = trim(req.getParameter("name"));
                String phone = trim(req.getParameter("phone"));
                Integer areaId = parseArea(req.getParameter("areaId"));
                if (name.isEmpty() || name.length() > 100) req.setAttribute("profileErr", "Please enter your name.");
                else if (!phone.matches("\\d{10}")) req.setAttribute("profileErr", "Phone must be a 10 digit number.");
                else {
                    dao.update(userId, name, phone, areaId);
                    session.setAttribute("userName", name);
                    req.setAttribute("profileMsg", "Profile updated.");
                }
            } else if ("password".equals(action)) {
                String oldPw = nz(req.getParameter("oldPassword"));
                String newPw = nz(req.getParameter("newPassword"));
                String confirm = nz(req.getParameter("confirmPassword"));
                if (newPw.length() < 8) req.setAttribute("pwErr", "New password must be at least 8 characters.");
                else if (!newPw.equals(confirm)) req.setAttribute("pwErr", "New passwords do not match.");
                else if (!dao.changePassword(userId, oldPw, newPw)) req.setAttribute("pwErr", "Old password is incorrect.");
                else req.setAttribute("pwMsg", "Password changed.");
            }
        } catch (Exception e) {
            getServletContext().log("Profile update failed", e);
            req.setAttribute("profileErr", "Server error. Please try again later.");
        }
        show(req, resp);
    }

    private void show(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        try {
            ProfileDAO dao = new ProfileDAO();
            req.setAttribute("profileUser", dao.findUser((Integer) req.getSession().getAttribute("userId")));
            req.setAttribute("areas", dao.areas());
        } catch (Exception e) {
            getServletContext().log("Profile load failed", e);
            req.setAttribute("profileErr", "Could not load your profile.");
        }
        req.getRequestDispatcher("/WEB-INF/views/profile.jsp").forward(req, resp);
    }

    private static String nz(String s) { return s == null ? "" : s; }
    private static String trim(String s) { return s == null ? "" : s.trim(); }
    private static Integer parseArea(String s) {
        try { return (s == null || s.isBlank()) ? null : Integer.valueOf(s.trim()); }
        catch (NumberFormatException e) { return null; }
    }
}
