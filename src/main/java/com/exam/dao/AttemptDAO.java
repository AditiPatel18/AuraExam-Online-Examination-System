package com.exam.dao;

import com.exam.model.Attempt;
import com.exam.model.Answer;
import com.exam.model.Result;
import com.exam.model.UserExamAttempt;
import com.exam.util.DatabaseConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

public class AttemptDAO {

    public int createAttempt(int userId, int examId) {
        String sql = "INSERT INTO user_exam_attempts (user_id, exam_id, status) VALUES (?, ?, 'IN_PROGRESS')";
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            
            pstmt.setInt(1, userId);
            pstmt.setInt(2, examId);
            
            int affected = pstmt.executeUpdate();
            if (affected > 0) {
                try (ResultSet rs = pstmt.getGeneratedKeys()) {
                    if (rs.next()) {
                        return rs.getInt(1);
                    }
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return -1;
    }

    public UserExamAttempt getAttemptById(int attemptId) {
        String sql = "SELECT * FROM user_exam_attempts WHERE id = ?";
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setInt(1, attemptId);
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    return new UserExamAttempt(
                            rs.getInt("id"),
                            rs.getInt("user_id"),
                            rs.getInt("exam_id"),
                            rs.getTimestamp("start_time"),
                            rs.getTimestamp("end_time"),
                            rs.getString("status")
                    );
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    public UserExamAttempt getActiveAttempt(int userId, int examId) {
        String sql = "SELECT * FROM user_exam_attempts WHERE user_id = ? AND exam_id = ? AND status = 'IN_PROGRESS' ORDER BY start_time DESC LIMIT 1";
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setInt(1, userId);
            pstmt.setInt(2, examId);
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    return new UserExamAttempt(
                            rs.getInt("id"),
                            rs.getInt("user_id"),
                            rs.getInt("exam_id"),
                            rs.getTimestamp("start_time"),
                            rs.getTimestamp("end_time"),
                            rs.getString("status")
                    );
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    public boolean saveAnswer(int attemptId, int questionId, Integer selectedOptionId) {
        // We will perform an upsert (insert or update)
        String checkSql = "SELECT id FROM answers WHERE attempt_id = ? AND question_id = ?";
        String updateSql = "UPDATE answers SET selected_option_id = ? WHERE attempt_id = ? AND question_id = ?";
        String insertSql = "INSERT INTO answers (attempt_id, question_id, selected_option_id) VALUES (?, ?, ?)";
        
        try (Connection conn = DatabaseConnection.getConnection()) {
            boolean exists = false;
            try (PreparedStatement pstmtCheck = conn.prepareStatement(checkSql)) {
                pstmtCheck.setInt(1, attemptId);
                pstmtCheck.setInt(2, questionId);
                try (ResultSet rs = pstmtCheck.executeQuery()) {
                    if (rs.next()) {
                        exists = true;
                    }
                }
            }
            
            if (exists) {
                try (PreparedStatement pstmtUpdate = conn.prepareStatement(updateSql)) {
                    if (selectedOptionId == null) {
                        pstmtUpdate.setNull(1, Types.INTEGER);
                    } else {
                        pstmtUpdate.setInt(1, selectedOptionId);
                    }
                    pstmtUpdate.setInt(2, attemptId);
                    pstmtUpdate.setInt(3, questionId);
                    return pstmtUpdate.executeUpdate() > 0;
                }
            } else {
                try (PreparedStatement pstmtInsert = conn.prepareStatement(insertSql)) {
                    pstmtInsert.setInt(1, attemptId);
                    pstmtInsert.setInt(2, questionId);
                    if (selectedOptionId == null) {
                        pstmtInsert.setNull(3, Types.INTEGER);
                    } else {
                        pstmtInsert.setInt(3, selectedOptionId);
                    }
                    return pstmtInsert.executeUpdate() > 0;
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    public Map<Integer, Integer> getAnswersForAttempt(int attemptId) {
        Map<Integer, Integer> answers = new HashMap<>();
        String sql = "SELECT question_id, selected_option_id FROM answers WHERE attempt_id = ?";
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setInt(1, attemptId);
            try (ResultSet rs = pstmt.executeQuery()) {
                while (rs.next()) {
                    int questionId = rs.getInt("question_id");
                    int optionId = rs.getInt("selected_option_id");
                    if (rs.wasNull()) {
                        answers.put(questionId, null);
                    } else {
                        answers.put(questionId, optionId);
                    }
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return answers;
    }

    public boolean submitAttempt(int attemptId, String status) {
        String sql = "UPDATE user_exam_attempts SET end_time = CURRENT_TIMESTAMP, status = ? WHERE id = ?";
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setString(1, status);
            pstmt.setInt(2, attemptId);
            return pstmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    public boolean createResult(Result result) {
        String sql = "INSERT INTO results (attempt_id, total_questions, correct_answers, score, percentage, status) VALUES (?, ?, ?, ?, ?, ?)";
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            
            pstmt.setInt(1, result.getAttemptId());
            pstmt.setInt(2, result.getTotalQuestions());
            pstmt.setInt(3, result.getCorrectAnswers());
            pstmt.setInt(4, result.getScore());
            pstmt.setDouble(5, result.getPercentage());
            pstmt.setString(6, result.getStatus());
            
            int affected = pstmt.executeUpdate();
            if (affected > 0) {
                try (ResultSet rs = pstmt.getGeneratedKeys()) {
                    if (rs.next()) {
                        result.setId(rs.getInt(1));
                    }
                }
                return true;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    public boolean updateResult(Result result) {
        String sql = "UPDATE results SET total_questions = ?, correct_answers = ?, score = ?, percentage = ?, status = ? WHERE attempt_id = ?";
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setInt(1, result.getTotalQuestions());
            pstmt.setInt(2, result.getCorrectAnswers());
            pstmt.setInt(3, result.getScore());
            pstmt.setDouble(4, result.getPercentage());
            pstmt.setString(5, result.getStatus());
            pstmt.setInt(6, result.getAttemptId());
            
            return pstmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    public Result getResultByAttemptId(int attemptId) {
        String sql = "SELECT r.*, e.title as exam_title, e.duration_minutes " +
                     "FROM results r " +
                     "JOIN user_exam_attempts uea ON r.attempt_id = uea.id " +
                     "JOIN exams e ON uea.exam_id = e.id " +
                     "WHERE r.attempt_id = ?";
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setInt(1, attemptId);
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    Result r = new Result(
                            rs.getInt("id"),
                            rs.getInt("attempt_id"),
                            rs.getInt("total_questions"),
                            rs.getInt("correct_answers"),
                            rs.getInt("score"),
                            rs.getDouble("percentage"),
                            rs.getString("status"),
                            rs.getTimestamp("created_at")
                    );
                    r.setExamTitle(rs.getString("exam_title"));
                    r.setDurationMinutes(rs.getInt("duration_minutes"));
                    return r;
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    public List<Result> getResultsByUserId(int userId) {
        List<Result> results = new ArrayList<>();
        String sql = "SELECT r.*, e.title as exam_title, e.duration_minutes " +
                     "FROM results r " +
                     "JOIN user_exam_attempts uea ON r.attempt_id = uea.id " +
                     "JOIN exams e ON uea.exam_id = e.id " +
                     "WHERE uea.user_id = ? " +
                     "ORDER BY r.created_at DESC";
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setInt(1, userId);
            try (ResultSet rs = pstmt.executeQuery()) {
                while (rs.next()) {
                    Result r = new Result(
                            rs.getInt("id"),
                            rs.getInt("attempt_id"),
                            rs.getInt("total_questions"),
                            rs.getInt("correct_answers"),
                            rs.getInt("score"),
                            rs.getDouble("percentage"),
                            rs.getString("status"),
                            rs.getTimestamp("created_at")
                    );
                    r.setExamTitle(rs.getString("exam_title"));
                    r.setDurationMinutes(rs.getInt("duration_minutes"));
                    results.add(r);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return results;
    }

    public List<Result> getAllResults() {
        List<Result> results = new ArrayList<>();
        String sql = "SELECT r.*, e.title as exam_title, e.duration_minutes, u.full_name as user_name " +
                     "FROM results r " +
                     "JOIN user_exam_attempts uea ON r.attempt_id = uea.id " +
                     "JOIN exams e ON uea.exam_id = e.id " +
                     "JOIN users u ON uea.user_id = u.id " +
                     "ORDER BY r.created_at DESC";
        try (Connection conn = DatabaseConnection.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            
            while (rs.next()) {
                Result r = new Result(
                        rs.getInt("id"),
                        rs.getInt("attempt_id"),
                        rs.getInt("total_questions"),
                        rs.getInt("correct_answers"),
                        rs.getInt("score"),
                        rs.getDouble("percentage"),
                        rs.getString("status"),
                        rs.getTimestamp("created_at")
                );
                r.setExamTitle(rs.getString("exam_title"));
                r.setDurationMinutes(rs.getInt("duration_minutes"));
                r.setUserName(rs.getString("user_name"));
                results.add(r);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return results;
    }

    /**
     * Returns all exam attempts as denormalized Attempt objects by joining
     * user_exam_attempts with results. Used for admin CSV export.
     */
    public List<Attempt> getAllAttempts() {
        List<Attempt> attempts = new ArrayList<>();
        String sql = "SELECT uea.id, uea.user_id, uea.exam_id, " +
                     "COALESCE(r.score, 0) as score, " +
                     "COALESCE(r.total_questions, 0) as total_questions, " +
                     "COALESCE(r.percentage, 0.0) as percentage, " +
                     "COALESCE(r.status, 'PENDING') as result_status, " +
                     "uea.start_time as attempt_date " +
                     "FROM user_exam_attempts uea " +
                     "LEFT JOIN results r ON uea.id = r.attempt_id " +
                     "WHERE uea.status IN ('SUBMITTED', 'TIMED_OUT') " +
                     "ORDER BY uea.start_time DESC";
        try (Connection conn = DatabaseConnection.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {

            while (rs.next()) {
                Attempt a = new Attempt();
                a.setId(rs.getInt("id"));
                a.setUserId(rs.getInt("user_id"));
                a.setExamId(rs.getInt("exam_id"));
                a.setScore(rs.getInt("score"));
                a.setTotalMarks(rs.getInt("total_questions"));
                a.setPercentage(rs.getDouble("percentage"));
                a.setPassed("PASS".equalsIgnoreCase(rs.getString("result_status")));
                a.setAttemptDate(rs.getTimestamp("attempt_date"));
                attempts.add(a);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return attempts;
    }

    public List<Result> getLeaderboard(int limit) {
        List<Result> leaderboard = new ArrayList<>();
        String sql = "SELECT u.full_name, AVG(r.percentage) as avg_percentage " +
                     "FROM results r " +
                     "JOIN user_exam_attempts uea ON r.attempt_id = uea.id " +
                     "JOIN users u ON uea.user_id = u.id " +
                     "GROUP BY u.id, u.full_name " +
                     "ORDER BY avg_percentage DESC LIMIT ?";
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setInt(1, limit);
            try (ResultSet rs = pstmt.executeQuery()) {
                while (rs.next()) {
                    Result r = new Result();
                    r.setUserName(rs.getString("full_name"));
                    r.setPercentage(rs.getDouble("avg_percentage"));
                    leaderboard.add(r);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return leaderboard;
    }
}
