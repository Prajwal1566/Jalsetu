package com.jalsetu.dao;

import com.jalsetu.util.DBConnection;
import com.jalsetu.util.PasswordUtil;

import java.sql.*;
import java.util.*;

/** All admin queries. Rows come back as String arrays (column order is given in each method). */
public class AdminDAO {

    private List<String[]> rows(String sql, Object... params) throws Exception {
        List<String[]> out = new ArrayList<>();
        try (Connection c = DBConnection.getConnection(); PreparedStatement ps = c.prepareStatement(sql)) {
            for (int i = 0; i < params.length; i++) ps.setObject(i + 1, params[i]);
            try (ResultSet rs = ps.executeQuery()) {
                int n = rs.getMetaData().getColumnCount();
                while (rs.next()) {
                    String[] r = new String[n];
                    for (int i = 0; i < n; i++) r[i] = rs.getString(i + 1);
                    out.add(r);
                }
            }
        }
        return out;
    }

    private int update(String sql, Object... params) throws Exception {
        try (Connection c = DBConnection.getConnection(); PreparedStatement ps = c.prepareStatement(sql)) {
            for (int i = 0; i < params.length; i++) ps.setObject(i + 1, params[i]);
            return ps.executeUpdate();
        }
    }

    private String formatDate(String column, boolean withTime) {
        if (DBConnection.usesPostgres()) {
            String pattern = withTime ? "DD Mon YYYY, HH12:MI AM" : "DD Mon YYYY";
            return "TO_CHAR(" + column + ", '" + pattern + "')";
        }
        String pattern = withTime ? "%d %b %Y, %h:%i %p" : "%d %b %Y";
        return "DATE_FORMAT(" + column + ", '" + pattern + "')";
    }

    private String formatTime(String column) {
        return DBConnection.usesPostgres()
                ? "TO_CHAR(CAST(" + column + " AS INTERVAL), 'HH24:MI')"
                : "TIME_FORMAT(" + column + ", '%H:%i')";
    }

    /** {residents, total, pending, inProgress, resolved, rejected} */
    public int[] overview() throws Exception {
        String[] r = rows("SELECT (SELECT COUNT(*) FROM users WHERE role = 'RESIDENT'), COUNT(*), "
                + "COUNT(CASE WHEN status = 'PENDING' THEN 1 END), COUNT(CASE WHEN status = 'IN_PROGRESS' THEN 1 END), "
                + "COUNT(CASE WHEN status = 'RESOLVED' THEN 1 END), COUNT(CASE WHEN status = 'REJECTED' THEN 1 END) "
                + "FROM complaints").get(0);
        int[] out = new int[r.length];
        for (int i = 0; i < r.length; i++) out[i] = (int) Double.parseDouble(r[i]);
        return out;
    }

    /** {category, count} */
    public List<String[]> byCategory() throws Exception {
        return rows("SELECT category, COUNT(*) FROM complaints GROUP BY category ORDER BY COUNT(*) DESC");
    }

    /** {ward, count} */
    public List<String[]> byWard() throws Exception {
        return rows("SELECT a.name, COUNT(c.id) FROM areas a LEFT JOIN complaints c ON c.area_id = a.id "
                + "GROUP BY a.id, a.name ORDER BY COUNT(c.id) DESC, a.name");
    }

    /** {id, resident, ward, category, status, date} */
    public List<String[]> complaints(String status, Integer ward, int limit) throws Exception {
        StringBuilder sql = new StringBuilder("SELECT c.id, u.full_name, a.name, c.category, c.status, "
                + formatDate("c.created_at", false) + " FROM complaints c "
                + "JOIN users u ON u.id = c.user_id JOIN areas a ON a.id = c.area_id WHERE 1 = 1");
        List<Object> p = new ArrayList<>();
        if (status != null) { sql.append(" AND c.status = ?"); p.add(status); }
        if (ward != null) { sql.append(" AND c.area_id = ?"); p.add(ward); }
        sql.append(" ORDER BY c.created_at DESC, c.id DESC LIMIT ").append(limit);
        return rows(sql.toString(), p.toArray());
    }

    /** {id, resident, phone, ward, category, description, status, remarks, created, updated} or null */
    public String[] complaint(int id) throws Exception {
        List<String[]> r = rows("SELECT c.id, u.full_name, COALESCE(u.phone, ''), a.name, c.category, c.description, c.status, "
                + "COALESCE(c.admin_remarks, ''), " + formatDate("c.created_at", true) + ", "
                + formatDate("c.updated_at", true) + " FROM complaints c "
                + "JOIN users u ON u.id = c.user_id JOIN areas a ON a.id = c.area_id WHERE c.id = ?", id);
        return r.isEmpty() ? null : r.get(0);
    }

    public void updateComplaint(int id, String status, String remarks) throws Exception {
        update("UPDATE complaints SET status = ?, admin_remarks = ? WHERE id = ?", status, remarks, id);
    }

    /** {id, name} */
    public List<String[]> areaList() throws Exception {
        return rows("SELECT id, name FROM areas ORDER BY id");
    }

    /** {id, ward, day, "06:00 - 08:00", notes} */
    public List<String[]> schedules() throws Exception {
        return rows("SELECT s.id, a.name, s.day_of_week, CONCAT(" + formatTime("s.start_time") + ", ' - ', "
                + formatTime("s.end_time") + "), "
                + "COALESCE(s.notes, '') FROM supply_schedules s JOIN areas a ON a.id = s.area_id "
                + "ORDER BY a.name, " + DashboardDAO.WEEKDAY_ORDER + ", s.start_time");
    }

    public void addSchedule(int areaId, String day, String start, String end, String notes) throws Exception {
        update("INSERT INTO supply_schedules (area_id, day_of_week, start_time, end_time, notes) "
                        + "VALUES (?, ?, CAST(? AS TIME), CAST(? AS TIME), ?)",
                areaId, day, start, end, notes);
    }

    public void deleteSchedule(int id) throws Exception {
        update("DELETE FROM supply_schedules WHERE id = ?", id);
    }

    /** {id, name, residents, complaints} */
    public List<String[]> areasWithCounts() throws Exception {
        return rows("SELECT a.id, a.name, (SELECT COUNT(*) FROM users u WHERE u.area_id = a.id), "
                + "(SELECT COUNT(*) FROM complaints c WHERE c.area_id = a.id) FROM areas a ORDER BY a.id");
    }

    public void addArea(String name) throws Exception {
        update("INSERT INTO areas (name) VALUES (?)", name);
    }

    public void deleteArea(int id) throws Exception {
        update("DELETE FROM areas WHERE id = ?", id);
    }

    /** {id, name, email, phone, role, ward, active YES/NO, joined, reset request time} */
    public List<String[]> users() throws Exception {
        return rows("SELECT u.id, u.full_name, u.email, COALESCE(u.phone, ''), u.role, COALESCE(a.name, '-'), "
                + "CASE WHEN u.active = 1 THEN 'YES' ELSE 'NO' END, " + formatDate("u.created_at", false)
                + ", u.reset_requested_at FROM users u LEFT JOIN areas a ON a.id = u.area_id "
                + "ORDER BY u.reset_requested_at IS NULL, u.reset_requested_at DESC, u.id DESC");
    }

    /** Admin accounts cannot be switched off from here. */
    public void setActive(int userId, boolean active) throws Exception {
        update("UPDATE users SET active = ? WHERE id = ? AND role <> 'ADMIN'", active ? 1 : 0, userId);
    }

    /** Sets a new password for a resident. Admin accounts cannot be reset from here. Returns true if a user was changed. */
    public boolean resetPassword(int userId, String newPassword) throws Exception {
        return update("UPDATE users SET password_hash = ?, reset_requested_at = NULL WHERE id = ? AND role <> 'ADMIN'",
                PasswordUtil.hash(newPassword), userId) > 0;
    }

    public void requestPasswordReset(String email) throws Exception {
        update("UPDATE users SET reset_requested_at = CURRENT_TIMESTAMP WHERE email = ? "
                + "AND role = 'RESIDENT' AND active = 1 AND reset_requested_at IS NULL", email);
    }
}
