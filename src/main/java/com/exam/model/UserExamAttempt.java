package com.exam.model;

import java.sql.Timestamp;

public class UserExamAttempt {
    private int id;
    private int userId;
    private int examId;
    private Timestamp startTime;
    private Timestamp endTime;
    private String status; // 'IN_PROGRESS', 'SUBMITTED', 'TIMED_OUT'

    public UserExamAttempt() {}

    public UserExamAttempt(int id, int userId, int examId, Timestamp startTime, Timestamp endTime, String status) {
        this.id = id;
        this.userId = userId;
        this.examId = examId;
        this.startTime = startTime;
        this.endTime = endTime;
        this.status = status;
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

    public Timestamp getStartTime() {
        return startTime;
    }

    public void setStartTime(Timestamp startTime) {
        this.startTime = startTime;
    }

    public Timestamp getEndTime() {
        return endTime;
    }

    public void setEndTime(Timestamp endTime) {
        this.endTime = endTime;
    }

    public String getStatus() {
        return status;
    }

    public void setStatus(String status) {
        this.status = status;
    }
}
