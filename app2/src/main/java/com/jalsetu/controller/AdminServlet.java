package com.jalsetu.controller;

import com.jalsetu.dao.AdminDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.security.SecureRandom;
import java.time.LocalTime;
import java.util.Set;

/** One servlet for all admin pages: /admin/dashboard, /complaints, /schedules, /areas, /users. */
@WebServlet("/admin/*")
public class AdminServlet extends HttpServlet {
    private static final Set<String> STATUSES = Set.of("PENDING", "IN_PROGRESS", "RESOLVED", "REJECTED");
    private static final Set<String> DAYS = Set.of("MON", "TUE", "WED", "THU", "FRI", "SAT", "SUN");
    private final AdminDAO dao = new AdminDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String path = req.getPathInfo() == null ? "/dashboard" : req.getPathInfo();
        try {
            switch (path) {
                case "/dashboard" -> {
                    req.setAttribute("overview", dao.overview());
                    req.setAttribute("byCategory", dao.byCategory());
                    req.setAttribute("byWard", dao.byWard());
                    req.setAttribute("recent", dao.complaints(null, null, 6));
                }
                case "/complaints" -> {
                    Integer id = parseInt(req.getParameter("id"));
                    if (id != null) {
                        String[] c = dao.complaint(id);
                        if (c != null) {
                            req.setAttribute("c", c);
                            forward(req, resp, "admin-complaint");
                            return;
                        }
                        req.getSession().setAttribute("flashErr", "Complaint not found.");
                    }
                    String status = req.getParameter("status");
                    if (status != null && !STATUSES.contains(status)) status = null;
                    Integer ward = parseInt(req.getParameter("ward"));
                    req.setAttribute("status", status);
                    req.setAttribute("ward", ward);
                    req.setAttribute("list", dao.complaints(status, ward, 200));
                    req.setAttribute("areas", dao.areaList());
                }
                case "/schedules" -> {
                    req.setAttribute("list", dao.schedules());
                    req.setAttribute("areas", dao.areaList());
                }
                case "/areas" -> req.setAttribute("list", dao.areasWithCounts());
                case "/users" -> req.setAttribute("list", dao.users());
                default -> {
                    resp.sendError(HttpServletResponse.SC_NOT_FOUND);
                    return;
                }
            }
        } catch (Exception e) {
            getServletContext().log("Admin page failed: " + path, e);
            req.getSession().setAttribute("flashErr", "Could not load this page. Please try again later.");
        }
        forward(req, resp, "admin-" + path.substring(1));
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        String path = req.getPathInfo() == null ? "" : req.getPathInfo();
        HttpSession session = req.getSession();
        String back = req.getContextPath() + "/admin" + path;
        try {
            switch (path) {
                case "/complaints" -> {
                    Integer id = parseInt(req.getParameter("id"));
                    String status = req.getParameter("status");
                    String remarks = trim(req.getParameter("remarks"));
                    if (id == null || status == null || !STATUSES.contains(status)) flash(session, null, "Please choose a valid status.");
                    else if (remarks.length() > 300) flash(session, null, "Remarks are too long (maximum 300 characters).");
                    else {
                        dao.updateComplaint(id, status, remarks);
                        flash(session, "Complaint #" + id + " updated.", null);
                    }
                    if (id != null) back += "?id=" + id;
                }
                case "/schedules" -> {
                    if ("delete".equals(req.getParameter("action"))) {
                        Integer id = parseInt(req.getParameter("id"));
                        if (id != null) dao.deleteSchedule(id);
                        flash(session, "Schedule removed.", null);
                    } else {
                        Integer areaId = parseInt(req.getParameter("areaId"));
                        String day = trim(req.getParameter("day"));
                        String notes = trim(req.getParameter("notes"));
                        String err = null;
                        LocalTime start = null, end = null;
                        try {
                            start = LocalTime.parse(trim(req.getParameter("start")));
                            end = LocalTime.parse(trim(req.getParameter("end")));
                        } catch (Exception e) { err = "Please enter valid start and end times."; }
                        if (err == null && (areaId == null || !DAYS.contains(day))) err = "Please choose a ward and a day.";
                        else if (err == null && !end.isAfter(start)) err = "End time must be after start time.";
                        else if (err == null && notes.length() > 200) err = "Notes are too long (maximum 200 characters).";
                        if (err != null) flash(session, null, err);
                        else {
                            dao.addSchedule(areaId, day, start.toString(), end.toString(), notes);
                            flash(session, "Schedule added.", null);
                        }
                    }
                }
                case "/areas" -> {
                    if ("delete".equals(req.getParameter("action"))) {
                        Integer id = parseInt(req.getParameter("id"));
                        try {
                            if (id != null) dao.deleteArea(id);
                            flash(session, "Ward deleted.", null);
                        } catch (Exception e) {
                            flash(session, null, "This ward is still used by residents, schedules or complaints, so it cannot be deleted.");
                        }
                    } else {
                        String name = trim(req.getParameter("name"));
                        if (name.isEmpty() || name.length() > 100) flash(session, null, "Please enter a ward name (up to 100 characters).");
                        else {
                            try {
                                dao.addArea(name);
                                flash(session, "Ward added.", null);
                            } catch (Exception e) {
                                flash(session, null, "A ward with this name already exists.");
                            }
                        }
                    }
                }
                case "/users" -> {
                    Integer id = parseInt(req.getParameter("id"));
                    boolean active = "1".equals(req.getParameter("active"));
                    int me = (Integer) session.getAttribute("userId");
                    if (id == null || id == me) flash(session, null, "You cannot change your own account here.");
                    else if ("reset".equals(req.getParameter("action"))) {
                        String temp = tempPassword();
                        if (dao.resetPassword(id, temp)) {
                            String who = "user #" + id;
                            for (String[] u : dao.users()) if (u[0].equals(String.valueOf(id))) who = u[2];
                            flash(session, "Temporary password for " + who + ": " + temp
                                    + "  (shown once, give it to the resident and ask them to change it under Profile)", null);
                        } else flash(session, null, "Password could not be reset for this account.");
                    }
                    else {
                        dao.setActive(id, active);
                        flash(session, active ? "User activated." : "User deactivated.", null);
                    }
                }
                default -> {
                    resp.sendError(HttpServletResponse.SC_NOT_FOUND);
                    return;
                }
            }
        } catch (Exception e) {
            getServletContext().log("Admin action failed: " + path, e);
            flash(session, null, "Server error. Please try again later.");
        }
        resp.sendRedirect(back);
    }


    private static final SecureRandom RANDOM = new SecureRandom();

    /** 10 characters, without look-alike letters (0/O, 1/l/I). */
    private static String tempPassword() {
        String chars = "ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnpqrstuvwxyz23456789";
        StringBuilder sb = new StringBuilder();
        for (int i = 0; i < 10; i++) sb.append(chars.charAt(RANDOM.nextInt(chars.length())));
        return sb.toString();
    }

    private void forward(HttpServletRequest req, HttpServletResponse resp, String view) throws ServletException, IOException {
        req.getRequestDispatcher("/WEB-INF/views/" + view + ".jsp").forward(req, resp);
    }

    private static void flash(HttpSession s, String ok, String err) {
        if (ok != null) s.setAttribute("flash", ok);
        if (err != null) s.setAttribute("flashErr", err);
    }
    private static String trim(String s) { return s == null ? "" : s.trim(); }
    private static Integer parseInt(String s) {
        try { return (s == null || s.isBlank()) ? null : Integer.valueOf(s.trim()); }
        catch (NumberFormatException e) { return null; }
    }
}
