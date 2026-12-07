package com.jalsetu.dao;

import com.jalsetu.model.Complaint;
import com.jalsetu.util.DBConnection;

import java.sql.*;
import java.text.SimpleDateFormat;
import java.util.*;

public class ComplaintDAO {

    /** Saves a new complaint (status PENDING) and returns its id. */
    public int create(int userId, int areaId, String category, String description) throws Exception {
        String sql = "INSERT INTO complaints (user_id, area_id, category, description) VALUES (?, ?, ?, ?)";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setInt(1, userId);
            ps.setInt(2, areaId);
            ps.setString(3, category);
            ps.setString(4, description);
            ps.executeUpdate();
            try (ResultSet rs = ps.getGeneratedKeys()) {
                rs.next();
                return rs.getInt(1);
            }
        }
    }

    /** The user's complaints, newest first. status may be null for all. */
    public List<Complaint> list(int userId, String status) throws Exception {
        List<Complaint> list = new ArrayList<>();
        SimpleDateFormat fmt = new SimpleDateFormat("dd MMM yyyy");
        String sql = "SELECT c.id, c.category, c.status, c.created_at, a.name FROM complaints c "
                   + "JOIN areas a ON a.id = c.area_id WHERE c.user_id = ?"
                   + (status == null ? "" : " AND c.status = ?") + " ORDER BY c.created_at DESC, c.id DESC";
        try (Connection c = DBConnection.getConnection(); PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setInt(1, userId);
            if (status != null) ps.setString(2, status);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Complaint x = new Complaint();
                    x.setId(rs.getInt("id"));
                    x.setCategory(rs.getString("category"));
                    x.setStatus(rs.getString("status"));
                    x.setCreatedAt(fmt.format(rs.getTimestamp("created_at")));
                    x.setAreaName(rs.getString("name"));
                    list.add(x);
                }
            }
        }
        return list;
    }

    /** One complaint, only if it belongs to this user (otherwise null). */
    public Complaint find(int id, int userId) throws Exception {
        SimpleDateFormat fmt = new SimpleDateFormat("dd MMM yyyy, hh:mm a");
        String sql = "SELECT c.id, c.category, c.description, c.status, c.admin_remarks, c.created_at, c.updated_at, a.name "
                   + "FROM complaints c JOIN areas a ON a.id = c.area_id WHERE c.id = ? AND c.user_id = ?";
        try (Connection c = DBConnection.getConnection(); PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setInt(1, id);
            ps.setInt(2, userId);
            try (ResultSet rs = ps.executeQuery()) {
                if (!rs.next()) return null;
                Complaint x = new Complaint();
                x.setId(rs.getInt("id"));
                x.setCategory(rs.getString("category"));
                x.setDescription(rs.getString("description"));
                x.setStatus(rs.getString("status"));
                x.setAdminRemarks(rs.getString("admin_remarks"));
                x.setCreatedAt(fmt.format(rs.getTimestamp("created_at")));
                x.setUpdatedAt(fmt.format(rs.getTimestamp("updated_at")));
                x.setAreaName(rs.getString("name"));
                return x;
            }
        }
    }
}
