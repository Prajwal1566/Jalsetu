package com.jalsetu.controller;

import com.jalsetu.dao.AdminDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;

/** Records resident password requests for the water office. */
@WebServlet("/forgot")
public class ForgotServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        resp.sendRedirect(req.getContextPath() + "/forgot.jsp");
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        String email = req.getParameter("email") == null ? "" : req.getParameter("email").trim().toLowerCase();
        if (!email.matches("^[^@\\s]+@[^@\\s]+\\.[^@\\s]+$")) {
            req.setAttribute("error", "Please enter the email you registered with.");
            req.getRequestDispatcher("/forgot.jsp").forward(req, resp);
            return;
        }
        try {
            new AdminDAO().requestPasswordReset(email);
            // Same answer whether or not the email exists, so this page cannot be used to find out who is registered.
            req.setAttribute("sent", Boolean.TRUE);
        } catch (Exception e) {
            getServletContext().log("Password request failed", e);
            req.setAttribute("error", "Server error. Please try again later.");
        }
        req.getRequestDispatcher("/forgot.jsp").forward(req, resp);
    }

}
