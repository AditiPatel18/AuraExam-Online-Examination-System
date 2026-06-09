package com.exam.model;

import java.sql.Timestamp;

/**
 * Denormalized attempt model combining user_exam_attempts and results data.
 * Used for admin CSV export and reporting features.
 */
public class Attempt {
    private int id;
    private int userId;
    private int examId;
    private int score;
    private double totalMarks;
    private double percentage;
    private boolean passed;
    private Timestamp attemptDate;

    public Attempt() {}

    public Attempt(int id, int userId, int examId, int score, double totalMarks,
                   double percentage, boolean passed, Timestamp attemptDate) {
        this.id = id;
        this.userId = userId;
        this.examId = examId;
        this.score = score;
        this.totalMarks = totalMarks;
        this.percentage = percentage;
        this.passed = passed;
        this.attemptDate = attemptDate;
    }

    public int getId() {
        return id;
    }

    public void setId(int id) {
        this.id = id;
    }

    public int getUserId() {
        return userId;
    }

    public void setUserId(int userId) {
        this.userId = userId;
    }

    public int getExamId() {
        return examId;
    }

    public void setExamId(int examId) {
        this.examId = examId;
    }

    public int getScore() {
        return score;
    }

    public void setScore(int score) {
        this.score = score;
    }

    public double getTotalMarks() {
        return totalMarks;
    }

    public void setTotalMarks(double totalMarks) {
        this.totalMarks = totalMarks;
    }

    public double getPercentage() {
        return percentage;
    }

    public void setPercentage(double percentage) {
        this.percentage = percentage;
    }

    public boolean isPassed() {
        return passed;
    }

    public void setPassed(boolean passed) {
        this.passed = passed;
    }

    public Timestamp getAttemptDate() {
        return attemptDate;
    }

    public void setAttemptDate(Timestamp attemptDate) {
        this.attemptDate = attemptDate;
    }
}
