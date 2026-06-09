package com.exam.dao;

import com.exam.model.User;
import com.exam.util.DatabaseConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class UserDAO {

    public boolean createUser(User user) {
        System.out.println("[UserDAO] Attempting to create user in DB: name=" + user.getName() + ", email=" + user.getEmail() + ", phone=" + user.getPhone());
        String sql = "INSERT INTO users (full_name, email, phone, password_hash, enrollment_no, department, status) VALUES (?, ?, ?, ?, ?, ?, ?)";
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            
            pstmt.setString(1, user.getName());
            pstmt.setString(2, user.getEmail());
            pstmt.setString(3, user.getPhone());
            pstmt.setString(4, user.getPassword());
            pstmt.setString(5, user.getEnrollmentNo());
            pstmt.setString(6, user.getDepartment());
            pstmt.setString(7, user.getStatus() != null ? user.getStatus() : "ACTIVE");
            
            int rowsAffected = pstmt.executeUpdate();
            System.out.println("[UserDAO] executeUpdate rows affected: " + rowsAffected);
            if (rowsAffected > 0) {
                try (ResultSet rs = pstmt.getGeneratedKeys()) {
                    if (rs.next()) {
                        user.setId(rs.getInt(1));
                        System.out.println("[UserDAO] User created successfully with ID: " + user.getId());
                    }
                }
                return true;
            }
        } catch (SQLException e) {
            System.err.println("[UserDAO] SQLException in createUser for email " + user.getEmail() + ": " + e.getMessage());
            e.printStackTrace();
            throw new RuntimeException("Database error during registration: " + e.getMessage(), e);
        }
        return false;
    }

    public User getUserByEmail(String email) {
        System.out.println("[UserDAO] getUserByEmail lookup: email=" + email);
        String sql = "SELECT * FROM users WHERE email = ?";
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setString(1, email);
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    User user = mapResultSetToUser(rs);
                    System.out.println("[UserDAO] User found in DB: id=" + user.getId() + ", email=" + user.getEmail());
                    return user;
                }
            }
            System.out.println("[UserDAO] User NOT found in DB for email=" + email);
        } catch (SQLException e) {
            System.err.println("[UserDAO] SQLException in getUserByEmail for email " + email + ": " + e.getMessage());
            e.printStackTrace();
            throw new RuntimeException("Database error during user lookup: " + e.getMessage(), e);
        }
        return null;
    }

    public User getUserById(int id) {
        System.out.println("[UserDAO] getUserById lookup: id=" + id);
        String sql = "SELECT * FROM users WHERE id = ?";
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setInt(1, id);
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    User user = mapResultSetToUser(rs);
                    System.out.println("[UserDAO] User found in DB: id=" + user.getId() + ", email=" + user.getEmail());
                    return user;
                }
            }
            System.out.println("[UserDAO] User NOT found in DB for id=" + id);
        } catch (SQLException e) {
            System.err.println("[UserDAO] SQLException in getUserById for id " + id + ": " + e.getMessage());
            e.printStackTrace();
            throw new RuntimeException("Database error during user by ID lookup: " + e.getMessage(), e);
        }
        return null;
    }

    public boolean isEmailUnique(String email, int excludeId) {
        System.out.println("[UserDAO] isEmailUnique check: email=" + email + ", excludeId=" + excludeId);
        String sql = "SELECT COUNT(*) FROM users WHERE email = ? AND id != ?";
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setString(1, email);
            pstmt.setInt(2, excludeId);
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    int count = rs.getInt(1);
                    boolean unique = (count == 0);
                    System.out.println("[UserDAO] isEmailUnique result: count=" + count + ", unique=" + unique);
                    return unique;
                }
            }
        } catch (SQLException e) {
            System.err.println("[UserDAO] SQLException in isEmailUnique for email " + email + ": " + e.getMessage());
            e.printStackTrace();
            throw new RuntimeException("Database error checking email uniqueness: " + e.getMessage(), e);
        }
        return false;
    }

    public boolean updateUser(User user) {
        String sql = "UPDATE users SET full_name = ?, email = ?, phone = ?, enrollment_no = ?, department = ? WHERE id = ?";
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setString(1, user.getName());
            pstmt.setString(2, user.getEmail());
            pstmt.setString(3, user.getPhone());
            pstmt.setString(4, user.getEnrollmentNo());
            pstmt.setString(5, user.getDepartment());
            pstmt.setInt(6, user.getId());
            
            return pstmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    public boolean updatePassword(int userId, String newHashedPassword) {
        String sql = "UPDATE users SET password_hash = ? WHERE id = ?";
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setString(1, newHashedPassword);
            pstmt.setInt(2, userId);
            
            return pstmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    public boolean updateUserStatus(int id, String status) {
        String sql = "UPDATE users SET status = ? WHERE id = ?";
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

    public List<User> getAllUsers() {
        List<User> users = new ArrayList<>();
        String sql = "SELECT * FROM users ORDER BY full_name ASC";
        try (Connection conn = DatabaseConnection.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            
            while (rs.next()) {
                users.add(mapResultSetToUser(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return users;
    }

    public boolean deleteUser(int id) {
        String sql = "DELETE FROM users WHERE id = ?";
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setInt(1, id);
            return pstmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    private User mapResultSetToUser(ResultSet rs) throws SQLException {
        User user = new User(
                rs.getInt("id"),
                rs.getString("full_name"),
                rs.getString("email"),
                rs.getString("phone"),
                rs.getString("password_hash"),
                null,
                null,
                "ACTIVE",
                rs.getTimestamp("created_at")
        );
        try {
            user.setStatus(rs.getString("status"));
            user.setEnrollmentNo(rs.getString("enrollment_no"));
            user.setDepartment(rs.getString("department"));
        } catch (SQLException e) {
            // Backward compatibility
        }
        return user;
    }
}
