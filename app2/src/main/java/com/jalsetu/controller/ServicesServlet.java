package com.jalsetu.controller;

import com.jalsetu.dao.ComplaintDAO;
import com.jalsetu.dao.DashboardDAO;
import com.jalsetu.dao.ProfileDAO;
import com.jalsetu.model.User;
import com.jalsetu.util.Categories;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;

/** Water Services page: supply schedule + complaint form. */
@WebServlet("/services")
public class ServicesServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        show(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        int userId = (Integer) req.getSession().getAttribute("userId");
        String category = trim(req.getParameter("category"));
        String desc = trim(req.getParameter("description"));
        Integer areaId = parseInt(req.getParameter("areaId"));

        String error = null;
        if (!Categories.isValid(category)) error = "Please choose the type of problem.";
        else if (areaId == null) error = "Please choose your ward.";
        else if (desc.length() < 10) error = "Please describe the problem (at least 10 characters).";
        else if (desc.length() > 1000) error = "Description is too long (maximum 1000 characters).";

        try {
            if (error == null) {
                boolean validWard = false;
                for (String[] a : new ProfileDAO().areas()) if (a[0].equals(String.valueOf(areaId))) validWard = true;
                if (!validWard) error = "Please choose a valid ward.";
            }
            if (error == null) {
                int id = new ComplaintDAO().create(userId, areaId, category, desc);
                resp.sendRedirect(req.getContextPath() + "/complaints?id=" + id + "&new=1");
                return;
            }
        } catch (Exception e) {
            getServletContext().log("Complaint submit failed", e);
            error = "Server error. Please try again later.";
        }
        req.setAttribute("formErr", error);
        req.setAttribute("fCategory", category);
        req.setAttribute("fArea", areaId == null ? "" : String.valueOf(areaId));
        req.setAttribute("fDesc", desc);
        show(req, resp);
    }

    private void show(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        try {
            ProfileDAO profile = new ProfileDAO();
            User u = (User) req.getAttribute("signedInUser");
            Integer ward = parseInt(req.getParameter("ward"));
            if (req.getParameter("ward") == null) ward = u.getAreaId();
            req.setAttribute("areas", profile.areas());
            req.setAttribute("ward", ward);
            req.setAttribute("userArea", u.getAreaId());
            req.setAttribute("schedules", new DashboardDAO().schedules(ward));
        } catch (Exception e) {
            getServletContext().log("Services load failed", e);
            req.setAttribute("pageErr", "Could not load this page. Please try again later.");
        }
        req.getRequestDispatcher("/WEB-INF/views/services.jsp").forward(req, resp);
    }

    private static String trim(String s) { return s == null ? "" : s.trim(); }
    private static Integer parseInt(String s) {
        try { return (s == null || s.isBlank()) ? null : Integer.valueOf(s.trim()); }
        catch (NumberFormatException e) { return null; }
    }
}
