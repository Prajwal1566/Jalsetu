package com.jalsetu.dao;

import com.jalsetu.model.Complaint;
import com.jalsetu.util.DBConnection;

import java.sql.*;
import java.text.SimpleDateFormat;
import java.util.*;

public class DashboardDAO {

    static final String WEEKDAY_ORDER = "CASE day_of_week WHEN 'MON' THEN 1 WHEN 'TUE' THEN 2 "
            + "WHEN 'WED' THEN 3 WHEN 'THU' THEN 4 WHEN 'FRI' THEN 5 WHEN 'SAT' THEN 6 WHEN 'SUN' THEN 7 ELSE 0 END";

    /** Returns {pending, inProgress, resolved} complaint counts for one user. */
    public int[] counts(int userId) throws Exception {
        int[] r = new int[3];
        String sql = "SELECT status, COUNT(*) FROM complaints WHERE user_id = ? GROUP BY status";
        try (Connection c = DBConnection.getConnection(); PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    String s = rs.getString(1);
                    if ("PENDING".equals(s)) r[0] = rs.getInt(2);
                    else if ("IN_PROGRESS".equals(s)) r[1] = rs.getInt(2);
                    else if ("RESOLVED".equals(s)) r[2] = rs.getInt(2);
                }
            }
        }
        return r;
    }

    public List<Complaint> recent(int userId, int limit) throws Exception {
        List<Complaint> list = new ArrayList<>();
        SimpleDateFormat fmt = new SimpleDateFormat("dd MMM yyyy");
        String sql = "SELECT id, category, status, created_at FROM complaints WHERE user_id = ? ORDER BY created_at DESC LIMIT ?";
        try (Connection c = DBConnection.getConnection(); PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ps.setInt(2, limit);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Complaint x = new Complaint();
                    x.setId(rs.getInt("id"));
                    x.setCategory(rs.getString("category"));
                    x.setStatus(rs.getString("status"));
                    x.setCreatedAt(fmt.format(rs.getTimestamp("created_at")));
                    list.add(x);
                }
            }
        }
        return list;
    }

    /** Each row: {day, "06:00 - 08:00", notes}. */
    public List<String[]> schedules(Integer areaId) throws Exception {
        List<String[]> list = new ArrayList<>();
        if (areaId == null) return list;
        String sql = "SELECT day_of_week, start_time, end_time, notes FROM supply_schedules WHERE area_id = ? "
                   + "ORDER BY " + WEEKDAY_ORDER + ", start_time";
        try (Connection c = DBConnection.getConnection(); PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setInt(1, areaId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(new String[]{rs.getString(1),
                            rs.getString(2).substring(0, 5) + " - " + rs.getString(3).substring(0, 5),
                            rs.getString(4) == null ? "" : rs.getString(4)});
                }
            }
        }
        return list;
    }
}
