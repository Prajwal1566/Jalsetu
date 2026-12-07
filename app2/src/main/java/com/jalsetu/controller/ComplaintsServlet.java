package com.jalsetu.controller;

import com.jalsetu.dao.ComplaintDAO;
import com.jalsetu.model.Complaint;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.util.Set;

/** My Complaints: the list, and one complaint's details when ?id= is given. */
@WebServlet("/complaints")
public class ComplaintsServlet extends HttpServlet {
    private static final Set<String> STATUSES = Set.of("PENDING", "IN_PROGRESS", "RESOLVED", "REJECTED");

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        int userId = (Integer) req.getSession().getAttribute("userId");
        ComplaintDAO dao = new ComplaintDAO();
        try {
            String idParam = req.getParameter("id");
            if (idParam != null) {
                Complaint c = null;
                try { c = dao.find(Integer.parseInt(idParam.trim()), userId); } catch (NumberFormatException ignored) { }
                if (c != null) {
                    req.setAttribute("complaint", c);
                    req.getRequestDispatcher("/WEB-INF/views/complaint-detail.jsp").forward(req, resp);
                    return;
                }
                req.setAttribute("error", "Complaint not found.");
            }
            String status = req.getParameter("status");
            if (status != null && !STATUSES.contains(status)) status = null;
            req.setAttribute("status", status);
            req.setAttribute("complaints", dao.list(userId, status));
        } catch (Exception e) {
            getServletContext().log("Complaints load failed", e);
            req.setAttribute("error", "Could not load your complaints. Please try again later.");
        }
        req.getRequestDispatcher("/WEB-INF/views/complaints.jsp").forward(req, resp);
    }
}
