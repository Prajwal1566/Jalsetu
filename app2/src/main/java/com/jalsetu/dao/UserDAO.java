package com.jalsetu.dao;

import com.jalsetu.model.User;
import com.jalsetu.util.DBConnection;
import com.jalsetu.util.PasswordUtil;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

public class UserDAO {

    public boolean emailExists(String email) throws Exception {
        String sql = "SELECT 1 FROM users WHERE email = ?";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setString(1, email);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }

    /** Creates a RESIDENT account. The plain password is hashed here and never stored. */
    public void register(String fullName, String email, String phone, String password, Integer areaId) throws Exception {
        String sql = "INSERT INTO users (full_name, email, phone, password_hash, role, area_id) VALUES (?, ?, ?, ?, 'RESIDENT', ?)";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setString(1, fullName);
            ps.setString(2, email);
            ps.setString(3, phone);
            ps.setString(4, PasswordUtil.hash(password));
            if (areaId == null) ps.setNull(5, java.sql.Types.INTEGER); else ps.setInt(5, areaId);
            ps.executeUpdate();
        }
    }

    /** Returns the user if email and password are correct and the account is active, otherwise null. */
    public User authenticate(String email, String password) throws Exception {
        String sql = "SELECT id, full_name, email, phone, password_hash, role, area_id, active FROM users WHERE email = ?";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setString(1, email);
            try (ResultSet rs = ps.executeQuery()) {
                if (!rs.next() || !rs.getBoolean("active")) return null;
                if (!PasswordUtil.verify(password, rs.getString("password_hash"))) return null;
                User u = new User();
                u.setId(rs.getInt("id"));
                u.setFullName(rs.getString("full_name"));
                u.setEmail(rs.getString("email"));
                u.setPhone(rs.getString("phone"));
                u.setRole(rs.getString("role"));
                int area = rs.getInt("area_id");
                u.setAreaId(rs.wasNull() ? null : area);
                return u;
            }
        }
    }

    /** Finds any account (active or not) by email, or null. */
    public User findByEmail(String email) throws Exception {
        String sql = "SELECT id, full_name, email, phone, role, area_id, active FROM users WHERE email = ?";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setString(1, email);
            try (ResultSet rs = ps.executeQuery()) {
                if (!rs.next()) return null;
                User u = new User();
                u.setId(rs.getInt("id"));
                u.setFullName(rs.getString("full_name"));
                u.setEmail(rs.getString("email"));
                u.setPhone(rs.getString("phone"));
                u.setRole(rs.getString("role"));
                int area = rs.getInt("area_id");
                u.setAreaId(rs.wasNull() ? null : area);
                u.setActive(rs.getBoolean("active"));
                return u;
            }
        }
    }

    /** Creates a RESIDENT account for someone signing in with Google. The password is random and unknown. */
    public User registerGoogle(String fullName, String email) throws Exception {
        byte[] b = new byte[24];
        new java.security.SecureRandom().nextBytes(b);
        String unusable = java.util.Base64.getEncoder().encodeToString(b);
        String name = (fullName == null || fullName.isBlank()) ? email : fullName;
        if (name.length() > 100) name = name.substring(0, 100);
        register(name, email, null, unusable, null);
        return findByEmail(email);
    }
}
