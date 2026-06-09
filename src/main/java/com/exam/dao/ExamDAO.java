package com.exam.dao;

import com.exam.model.Exam;
import com.exam.util.DatabaseConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class ExamDAO {

    public boolean createExam(Exam exam) {
        String sql = "INSERT INTO exams (title, description, subject, duration_minutes, total_marks, passing_marks, pass_percentage, instructions, status, start_time, end_time) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            
            pstmt.setString(1, exam.getTitle());
            pstmt.setString(2, exam.getDescription());
            pstmt.setString(3, exam.getSubject());
            pstmt.setInt(4, exam.getDurationMinutes());
            pstmt.setInt(5, exam.getTotalMarks());
            pstmt.setInt(6, exam.getPassingMarks());
            pstmt.setDouble(7, exam.getPassPercentage());
            pstmt.setString(8, exam.getInstructions());
            pstmt.setString(9, exam.getStatus() != null ? exam.getStatus() : "ACTIVE");
            pstmt.setTimestamp(10, exam.getStartTime());
            pstmt.setTimestamp(11, exam.getEndTime());
            
            int affected = pstmt.executeUpdate();
            if (affected > 0) {
                try (ResultSet rs = pstmt.getGeneratedKeys()) {
                    if (rs.next()) {
                        exam.setId(rs.getInt(1));
                    }
                }
                return true;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    public Exam getExamById(int id) {
        String sql = "SELECT * FROM exams WHERE id = ?";
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setInt(1, id);
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    return mapResultSetToExam(rs);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    public List<Exam> getAllExams() {
        List<Exam> exams = new ArrayList<>();
        String sql = "SELECT * FROM exams ORDER BY id DESC";
        try (Connection conn = DatabaseConnection.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            
            while (rs.next()) {
                exams.add(mapResultSetToExam(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return exams;
    }

    public List<Exam> getActiveExams() {
        List<Exam> exams = new ArrayList<>();
        String sql = "SELECT * FROM exams WHERE status = 'ACTIVE' ORDER BY start_time ASC";
        try (Connection conn = DatabaseConnection.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            
            while (rs.next()) {
                exams.add(mapResultSetToExam(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return exams;
    }

    public List<Exam> getUpcomingExams() {
        List<Exam> exams = new ArrayList<>();
        String sql = "SELECT * FROM exams WHERE status = 'UPCOMING' ORDER BY start_time ASC";
        try (Connection conn = DatabaseConnection.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            
            while (rs.next()) {
                exams.add(mapResultSetToExam(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return exams;
    }

    public void updateExamStatuses() {
        String sql = "UPDATE exams SET status = CASE " +
                     "WHEN start_time > NOW() THEN 'UPCOMING' " +
                     "WHEN start_time <= NOW() AND end_time >= NOW() THEN 'ACTIVE' " +
                     "WHEN end_time < NOW() THEN 'COMPLETED' " +
                     "ELSE status END " +
                     "WHERE status != 'DISABLED' AND start_time IS NOT NULL AND end_time IS NOT NULL";
        try (Connection conn = DatabaseConnection.getConnection();
             Statement stmt = conn.createStatement()) {
            stmt.executeUpdate(sql);
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }

    public boolean updateExam(Exam exam) {
        String sql = "UPDATE exams SET title = ?, description = ?, subject = ?, duration_minutes = ?, total_marks = ?, passing_marks = ?, pass_percentage = ?, instructions = ?, status = ?, start_time = ?, end_time = ? WHERE id = ?";
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setString(1, exam.getTitle());
            pstmt.setString(2, exam.getDescription());
            pstmt.setString(3, exam.getSubject());
            pstmt.setInt(4, exam.getDurationMinutes());
            pstmt.setInt(5, exam.getTotalMarks());
            pstmt.setInt(6, exam.getPassingMarks());
            pstmt.setDouble(7, exam.getPassPercentage());
            pstmt.setString(8, exam.getInstructions());
            pstmt.setString(9, exam.getStatus() != null ? exam.getStatus() : "ACTIVE");
            pstmt.setTimestamp(10, exam.getStartTime());
            pstmt.setTimestamp(11, exam.getEndTime());
            pstmt.setInt(12, exam.getId());
            
            return pstmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    public boolean deleteExam(int id) {
        String sql = "DELETE FROM exams WHERE id = ?";
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setInt(1, id);
            return pstmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    public boolean updateExamStatus(int id, String status) {
        String sql = "UPDATE exams SET status = ? WHERE id = ?";
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setString(1, status);
            pstmt.setInt(2, id);
            return pstmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    private Exam mapResultSetToExam(ResultSet rs) throws SQLException {
        Exam exam = new Exam(
                rs.getInt("id"),
                rs.getString("title"),
                rs.getString("description"),
                rs.getString("subject"),
                rs.getInt("duration_minutes"),
                rs.getInt("total_marks"),
                rs.getInt("passing_marks"),
                rs.getDouble("pass_percentage"),
                rs.getString("instructions"),
                "ACTIVE",
                null,
                null,
                rs.getTimestamp("created_at")
        );
        try {
            exam.setStatus(rs.getString("status"));
            exam.setStartTime(rs.getTimestamp("start_time"));
            exam.setEndTime(rs.getTimestamp("end_time"));
        } catch (SQLException e) {
            // Columns might not exist if schema not fully patched, fallback handled silently
        }
        return exam;
    }
}
