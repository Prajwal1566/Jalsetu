package com.jalsetu.controller;

import com.jalsetu.dao.DashboardDAO;
import com.jalsetu.dao.ProfileDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;

/** Public Water Schedule page: choose a ward from the list and see only that ward's timings. No login needed. */
@WebServlet("/schedule")
public class ScheduleServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        Integer ward = null;
        try {
            String w = req.getParameter("ward");
            if (w != null && !w.isBlank()) ward = Integer.valueOf(w.trim());
        } catch (NumberFormatException ignored) { }
        try {
            req.setAttribute("areas", new ProfileDAO().areas());
            req.setAttribute("ward", ward);
            req.setAttribute("schedules", new DashboardDAO().schedules(ward));
        } catch (Exception e) {
            getServletContext().log("Schedule load failed", e);
            req.setAttribute("pageErr", "Could not load the schedule. Please try again later.");
        }
        req.getRequestDispatcher("/WEB-INF/views/schedule.jsp").forward(req, resp);
    }
}
