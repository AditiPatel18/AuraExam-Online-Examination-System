package com.exam.dao;

import com.exam.model.Option;
import com.exam.model.Question;
import com.exam.util.DatabaseConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class QuestionDAO {

    public boolean createQuestion(Question question) {
        String sqlQuestion = "INSERT INTO questions (exam_id, question_text, marks) VALUES (?, ?, ?)";
        String sqlOption = "INSERT INTO options (question_id, option_text, option_letter, is_correct) VALUES (?, ?, ?, ?)";
        
        Connection conn = null;
        try {
            conn = DatabaseConnection.getConnection();
            conn.setAutoCommit(false); // Use transaction

            try (PreparedStatement pstmtQ = conn.prepareStatement(sqlQuestion, Statement.RETURN_GENERATED_KEYS)) {
                pstmtQ.setInt(1, question.getExamId());
                pstmtQ.setString(2, question.getQuestionText());
                pstmtQ.setInt(3, question.getMarks());
                
                int affectedQ = pstmtQ.executeUpdate();
                if (affectedQ == 0) {
                    conn.rollback();
                    return false;
                }

                try (ResultSet rs = pstmtQ.getGeneratedKeys()) {
                    if (rs.next()) {
                        question.setId(rs.getInt(1));
                    }
                }
            }

            try (PreparedStatement pstmtO = conn.prepareStatement(sqlOption)) {
                for (Option option : question.getOptions()) {
                    pstmtO.setInt(1, question.getId());
                    pstmtO.setString(2, option.getOptionText());
                    pstmtO.setString(3, String.valueOf(option.getOptionLetter()));
                    pstmtO.setBoolean(4, option.isCorrect());
                    pstmtO.addBatch();
                }
                pstmtO.executeBatch();
            }

            conn.commit();
            return true;
        } catch (SQLException e) {
            e.printStackTrace();
            if (conn != null) {
                try {
                    conn.rollback();
                } catch (SQLException ex) {
                    ex.printStackTrace();
                }
            }
        } finally {
            if (conn != null) {
                try {
                    conn.setAutoCommit(true);
                    conn.close();
                } catch (SQLException e) {
                    e.printStackTrace();
                }
            }
        }
        return false;
    }

    public Question getQuestionById(int id) {
        String sqlQ = "SELECT * FROM questions WHERE id = ?";
        String sqlO = "SELECT * FROM options WHERE question_id = ? ORDER BY option_letter ASC";
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement pstmtQ = conn.prepareStatement(sqlQ)) {
            
            pstmtQ.setInt(1, id);
            try (ResultSet rsQ = pstmtQ.executeQuery()) {
                if (rsQ.next()) {
                    Question q = new Question(
                            rsQ.getInt("id"),
                            rsQ.getInt("exam_id"),
                            rsQ.getString("question_text"),
                            rsQ.getInt("marks")
                    );
                    
                    // Fetch options
                    try (PreparedStatement pstmtO = conn.prepareStatement(sqlO)) {
                        pstmtO.setInt(1, id);
                        try (ResultSet rsO = pstmtO.executeQuery()) {
                            while (rsO.next()) {
                                q.addOption(new Option(
                                        rsO.getInt("id"),
                                        rsO.getInt("question_id"),
                                        rsO.getString("option_text"),
                                        rsO.getString("option_letter").charAt(0),
                                        rsO.getBoolean("is_correct")
                                ));
                            }
                        }
                    }
                    return q;
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    public Option getOptionById(int id) {
        String sql = "SELECT * FROM options WHERE id = ?";
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setInt(1, id);
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    return new Option(
                            rs.getInt("id"),
                            rs.getInt("question_id"),
                            rs.getString("option_text"),
                            rs.getString("option_letter").charAt(0),
                            rs.getBoolean("is_correct")
                    );
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    public List<Question> getQuestionsByExamId(int examId) {
        List<Question> questions = new ArrayList<>();
        String sqlQ = "SELECT * FROM questions WHERE exam_id = ? ORDER BY id ASC";
        String sqlO = "SELECT * FROM options WHERE question_id = ? ORDER BY option_letter ASC";
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement pstmtQ = conn.prepareStatement(sqlQ)) {
            
            pstmtQ.setInt(1, examId);
            try (ResultSet rsQ = pstmtQ.executeQuery()) {
                while (rsQ.next()) {
                    Question q = new Question(
                            rsQ.getInt("id"),
                            rsQ.getInt("exam_id"),
                            rsQ.getString("question_text"),
                            rsQ.getInt("marks")
                    );
                    
                    // Fetch options for each question
                    try (PreparedStatement pstmtO = conn.prepareStatement(sqlO)) {
                        pstmtO.setInt(1, q.getId());
                        try (ResultSet rsO = pstmtO.executeQuery()) {
                            while (rsO.next()) {
                                q.addOption(new Option(
                                        rsO.getInt("id"),
                                        rsO.getInt("question_id"),
                                        rsO.getString("option_text"),
                                        rsO.getString("option_letter").charAt(0),
                                        rsO.getBoolean("is_correct")
                                ));
                            }
                        }
                    }
                    questions.add(q);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return questions;
    }

    public boolean updateQuestion(Question question) {
        String sqlQ = "UPDATE questions SET question_text = ?, marks = ? WHERE id = ?";
        String sqlDelO = "DELETE FROM options WHERE question_id = ?";
        String sqlInsO = "INSERT INTO options (question_id, option_text, option_letter, is_correct) VALUES (?, ?, ?, ?)";
        
        Connection conn = null;
        try {
            conn = DatabaseConnection.getConnection();
            conn.setAutoCommit(false);

            // 1. Update Question text and marks
            try (PreparedStatement pstmtQ = conn.prepareStatement(sqlQ)) {
                pstmtQ.setString(1, question.getQuestionText());
                pstmtQ.setInt(2, question.getMarks());
                pstmtQ.setInt(3, question.getId());
                pstmtQ.executeUpdate();
            }

            // 2. Delete existing options
            try (PreparedStatement pstmtDelO = conn.prepareStatement(sqlDelO)) {
                pstmtDelO.setInt(1, question.getId());
                pstmtDelO.executeUpdate();
            }

            // 3. Insert new options
            try (PreparedStatement pstmtInsO = conn.prepareStatement(sqlInsO)) {
                for (Option option : question.getOptions()) {
                    pstmtInsO.setInt(1, question.getId());
                    pstmtInsO.setString(2, option.getOptionText());
                    pstmtInsO.setString(3, String.valueOf(option.getOptionLetter()));
                    pstmtInsO.setBoolean(4, option.isCorrect());
                    pstmtInsO.addBatch();
                }
                pstmtInsO.executeBatch();
            }

            conn.commit();
            return true;
        } catch (SQLException e) {
            e.printStackTrace();
            if (conn != null) {
                try {
                    conn.rollback();
                } catch (SQLException ex) {
                    ex.printStackTrace();
                }
            }
        } finally {
            if (conn != null) {
                try {
                    conn.setAutoCommit(true);
                    conn.close();
                } catch (SQLException e) {
                    e.printStackTrace();
                }
            }
        }
        return false;
    }

    public boolean deleteQuestion(int id) {
        String sql = "DELETE FROM questions WHERE id = ?";
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setInt(1, id);
            return pstmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    /**
     * Adds a question using flat convenience fields (optionA, optionB, optionC, optionD, correctOption).
     * Used by the CSV bulk upload path in AdminServlet.
     * Converts the flat fields to Option objects and delegates to createQuestion().
     */
    public boolean addQuestion(Question question) {
        if (question == null || question.getQuestionText() == null || question.getQuestionText().trim().isEmpty()) {
            return false;
        }

        String correctOpt = question.getCorrectOption();

        List<Option> options = new ArrayList<>();
        if (question.getOptionA() != null && !question.getOptionA().trim().isEmpty()) {
            options.add(new Option(0, 0, question.getOptionA().trim(), 'A', "A".equalsIgnoreCase(correctOpt)));
        }
        if (question.getOptionB() != null && !question.getOptionB().trim().isEmpty()) {
            options.add(new Option(0, 0, question.getOptionB().trim(), 'B', "B".equalsIgnoreCase(correctOpt)));
        }
        if (question.getOptionC() != null && !question.getOptionC().trim().isEmpty()) {
            options.add(new Option(0, 0, question.getOptionC().trim(), 'C', "C".equalsIgnoreCase(correctOpt)));
        }
        if (question.getOptionD() != null && !question.getOptionD().trim().isEmpty()) {
            options.add(new Option(0, 0, question.getOptionD().trim(), 'D', "D".equalsIgnoreCase(correctOpt)));
        }

        question.setOptions(options);
        return createQuestion(question);
    }
}
