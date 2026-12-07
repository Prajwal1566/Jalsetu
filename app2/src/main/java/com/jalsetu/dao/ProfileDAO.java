package com.jalsetu.dao;

import com.jalsetu.model.User;
import com.jalsetu.util.DBConnection;
import com.jalsetu.util.PasswordUtil;

import java.sql.*;
import java.util.*;

public class ProfileDAO {

    public User findUser(int id) throws Exception {
        String sql = "SELECT id, full_name, email, phone, role, area_id, active FROM users WHERE id = ?";
        try (Connection c = DBConnection.getConnection(); PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (!rs.next()) return null;
                User u = new User();
                u.setId(rs.getInt("id"));
                u.setFullName(rs.getString("full_name"));
                u.setEmail(rs.getString("email"));
                u.setPhone(rs.getString("phone"));
                u.setRole(rs.getString("role"));
                u.setActive(rs.getBoolean("active"));
                int a = rs.getInt("area_id");
                u.setAreaId(rs.wasNull() ? null : a);
                return u;
            }
        }
    }

    /** Each row: {id, name}. */
    public List<String[]> areas() throws Exception {
        List<String[]> list = new ArrayList<>();
        try (Connection c = DBConnection.getConnection(); Statement st = c.createStatement();
             ResultSet rs = st.executeQuery("SELECT id, name FROM areas ORDER BY id")) {
            while (rs.next()) list.add(new String[]{rs.getString(1), rs.getString(2)});
        }
        return list;
    }

    public String areaName(Integer areaId) throws Exception {
        if (areaId == null) return null;
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement("SELECT name FROM areas WHERE id = ?")) {
            ps.setInt(1, areaId);
            try (ResultSet rs = ps.executeQuery()) { return rs.next() ? rs.getString(1) : null; }
        }
    }

    public void update(int id, String name, String phone, Integer areaId) throws Exception {
        String sql = "UPDATE users SET full_name = ?, phone = ?, area_id = ? WHERE id = ?";
        try (Connection c = DBConnection.getConnection(); PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setString(1, name);
            ps.setString(2, phone);
            if (areaId == null) ps.setNull(3, Types.INTEGER); else ps.setInt(3, areaId);
            ps.setInt(4, id);
            ps.executeUpdate();
        }
    }

    /** Returns false when the old password is wrong. */
    public boolean changePassword(int id, String oldPassword, String newPassword) throws Exception {
        try (Connection c = DBConnection.getConnection()) {
            String stored;
            try (PreparedStatement ps = c.prepareStatement("SELECT password_hash FROM users WHERE id = ?")) {
                ps.setInt(1, id);
                try (ResultSet rs = ps.executeQuery()) {
                    if (!rs.next()) return false;
                    stored = rs.getString(1);
                }
            }
            if (!PasswordUtil.verify(oldPassword, stored)) return false;
            try (PreparedStatement ps = c.prepareStatement("UPDATE users SET password_hash = ? WHERE id = ?")) {
                ps.setString(1, PasswordUtil.hash(newPassword));
                ps.setInt(2, id);
                ps.executeUpdate();
            }
            return true;
        }
    }
}
