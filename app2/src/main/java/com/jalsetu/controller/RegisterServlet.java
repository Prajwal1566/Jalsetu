package com.jalsetu.controller;

import com.jalsetu.dao.UserDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;

@WebServlet("/register")
public class RegisterServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        resp.sendRedirect(req.getContextPath() + "/register.jsp");
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        String name = trim(req.getParameter("name"));
        String email = trim(req.getParameter("email")).toLowerCase();
        String phone = trim(req.getParameter("phone"));
        String password = req.getParameter("password") == null ? "" : req.getParameter("password");
        String confirm = req.getParameter("confirmPassword") == null ? "" : req.getParameter("confirmPassword");

        String error = null;
        if (name.isEmpty() || name.length() > 100) error = "Please enter your name.";
        else if (!email.matches("^[^@\\s]+@[^@\\s]+\\.[^@\\s]+$")) error = "Please enter a valid email.";
        else if (!phone.matches("\\d{10}")) error = "Phone must be a 10 digit number.";
        else if (password.length() < 8) error = "Password must be at least 8 characters.";
        else if (!password.equals(confirm)) error = "Passwords do not match.";

        try {
            UserDAO dao = new UserDAO();
            if (error == null && dao.emailExists(email)) error = "This email is already registered.";
            if (error == null) {
                dao.register(name, email, phone, password, parseArea(req.getParameter("areaId")));
                resp.sendRedirect(req.getContextPath() + "/login.jsp?registered=1");
                return;
            }
        } catch (Exception e) {
            getServletContext().log("Registration failed", e);
            error = "Server error. Please try again later.";
        }
        req.setAttribute("error", error);
        req.getRequestDispatcher("/register.jsp").forward(req, resp);
    }

    private static String trim(String s) { return s == null ? "" : s.trim(); }

    private static Integer parseArea(String s) {
        try { return (s == null || s.isBlank()) ? null : Integer.valueOf(s.trim()); }
        catch (NumberFormatException e) { return null; }
    }
}
