package com.exam.dao;

import com.exam.model.ActivityLog;
import com.exam.util.DatabaseConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class ActivityLogDAO {

    public void logActivity(Integer adminId, String action, String entityType, Integer entityId, String details) {
        String sql = "INSERT INTO activity_logs (admin_id, action, entity_type, entity_id, details) VALUES (?, ?, ?, ?, ?)";
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            if (adminId != null) pstmt.setInt(1, adminId); else pstmt.setNull(1, Types.INTEGER);
            pstmt.setString(2, action);
            pstmt.setString(3, entityType);
            if (entityId != null) pstmt.setInt(4, entityId); else pstmt.setNull(4, Types.INTEGER);
            pstmt.setString(5, details);
            
            pstmt.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }

    public List<ActivityLog> getRecentLogs(int limit) {
        List<ActivityLog> logs = new ArrayList<>();
        String sql = "SELECT * FROM activity_logs ORDER BY timestamp DESC LIMIT ?";
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setInt(1, limit);
            try (ResultSet rs = pstmt.executeQuery()) {
                while (rs.next()) {
                    logs.add(new ActivityLog(
                            rs.getInt("id"),
                            rs.getObject("admin_id") != null ? rs.getInt("admin_id") : null,
                            rs.getString("action"),
                            rs.getString("entity_type"),
                            rs.getObject("entity_id") != null ? rs.getInt("entity_id") : null,
                            rs.getString("details"),
                            rs.getTimestamp("timestamp")
                    ));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return logs;
    }
}
