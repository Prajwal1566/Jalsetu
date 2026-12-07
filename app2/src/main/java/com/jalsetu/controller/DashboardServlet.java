package com.jalsetu.controller;

import com.jalsetu.dao.DashboardDAO;
import com.jalsetu.dao.ProfileDAO;
import com.jalsetu.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;

@WebServlet("/dashboard")
public class DashboardServlet extends HttpServlet {
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        int userId = (Integer) req.getSession().getAttribute("userId");
        try {
            DashboardDAO dao = new DashboardDAO();
            ProfileDAO profile = new ProfileDAO();
            User user = (User) req.getAttribute("signedInUser");
            req.setAttribute("counts", dao.counts(userId));
            req.setAttribute("recent", dao.recent(userId, 5));
            req.setAttribute("schedules", dao.schedules(user.getAreaId()));
            req.setAttribute("areaId", user.getAreaId());
            req.setAttribute("areaName", profile.areaName(user.getAreaId()));
        } catch (Exception e) {
            getServletContext().log("Dashboard failed", e);
            req.setAttribute("error", "Could not load your dashboard. Please try again later.");
        }
        req.getRequestDispatcher("/WEB-INF/views/dashboard.jsp").forward(req, resp);
    }
}
