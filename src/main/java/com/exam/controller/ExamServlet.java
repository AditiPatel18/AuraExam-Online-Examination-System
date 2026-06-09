package com.exam.controller;

import com.exam.dao.AttemptDAO;
import com.exam.dao.ExamDAO;
import com.exam.dao.QuestionDAO;
import com.exam.model.*;
import com.google.gson.Gson;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.sql.Timestamp;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@WebServlet(urlPatterns = {
    "/user/exam/instructions",
    "/user/exam/start",
    "/user/exam/room",
    "/user/exam/save-answer",
    "/user/exam/submit",
    "/user/exam/result"
})
public class ExamServlet extends HttpServlet {
    private final ExamDAO examDAO = new ExamDAO();
    private final QuestionDAO questionDAO = new QuestionDAO();
    private final AttemptDAO attemptDAO = new AttemptDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        String path = request.getServletPath();

        if ("/user/exam/instructions".equals(path)) {
            showInstructions(request, response);
        } else if ("/user/exam/start".equals(path)) {
            startExam(request, response);
        } else if ("/user/exam/room".equals(path)) {
            showExamRoom(request, response);
        } else if ("/user/exam/result".equals(path)) {
            showResult(request, response);
        } else {
            response.sendRedirect(request.getContextPath() + "/user/dashboard");
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        String path = request.getServletPath();

        if ("/user/exam/save-answer".equals(path)) {
            saveAnswerAjax(request, response);
        } else if ("/user/exam/submit".equals(path)) {
            submitExam(request, response);
        } else {
            response.sendRedirect(request.getContextPath() + "/user/dashboard");
        }
    }

    private void showInstructions(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        String examIdParam = request.getParameter("examId");
        if (examIdParam == null) {
            response.sendRedirect(request.getContextPath() + "/user/dashboard");
            return;
        }

        try {
            int examId = Integer.parseInt(examIdParam);
            Exam exam = examDAO.getExamById(examId);
            if (exam == null) {
                response.sendRedirect(request.getContextPath() + "/user/dashboard");
                return;
            }
            
            // Check if there's already an active attempt for this exam
            HttpSession session = request.getSession();
            User user = (User) session.getAttribute("user");
            UserExamAttempt activeAttempt = attemptDAO.getActiveAttempt(user.getId(), examId);
            
            request.setAttribute("exam", exam);
            request.setAttribute("activeAttempt", activeAttempt);
            request.getRequestDispatcher("/WEB-INF/views/user/instructions.jsp").forward(request, response);
        } catch (NumberFormatException e) {
            response.sendRedirect(request.getContextPath() + "/user/dashboard");
        }
    }

    private void startExam(HttpServletRequest request, HttpServletResponse response) 
            throws IOException {
        String examIdParam = request.getParameter("examId");
        if (examIdParam == null) {
            response.sendRedirect(request.getContextPath() + "/user/dashboard");
            return;
        }

        try {
            int examId = Integer.parseInt(examIdParam);
            Exam exam = examDAO.getExamById(examId);

            HttpSession session = request.getSession();
            User user = (User) session.getAttribute("user");
            
            if (exam == null || "INACTIVE".equalsIgnoreCase(exam.getStatus())) {
                session.setAttribute("errorMessage", "This exam is currently not available.");
                response.sendRedirect(request.getContextPath() + "/user/dashboard");
                return;
            }

            long now = System.currentTimeMillis();
            if (exam.getStartTime() != null && now < exam.getStartTime().getTime()) {
                session.setAttribute("errorMessage", "This exam has not started yet.");
                response.sendRedirect(request.getContextPath() + "/user/dashboard");
                return;
            }
            if (exam.getEndTime() != null && now > exam.getEndTime().getTime()) {
                session.setAttribute("errorMessage", "This exam has already ended.");
                response.sendRedirect(request.getContextPath() + "/user/dashboard");
                return;
            }

            System.out.println("[AuraExam Log] Session validated for user: " + (user != null ? user.getEmail() : "null") + ", preparing attempt for examId: " + examId);

            // Check if there is an active in-progress attempt already
            UserExamAttempt activeAttempt = attemptDAO.getActiveAttempt(user.getId(), examId);
            int attemptId;
            if (activeAttempt != null) {
                attemptId = activeAttempt.getId();
            } else {
                attemptId = attemptDAO.createAttempt(user.getId(), examId);
            }

            if (attemptId > 0) {
                response.sendRedirect(request.getContextPath() + "/user/exam/room?attemptId=" + attemptId);
            } else {
                session.setAttribute("errorMessage", "Could not start exam due to a server error. Try again.");
                response.sendRedirect(request.getContextPath() + "/user/dashboard");
            }
        } catch (NumberFormatException e) {
            response.sendRedirect(request.getContextPath() + "/user/dashboard");
        }
    }

    private void showExamRoom(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        String attemptIdParam = request.getParameter("attemptId");
        if (attemptIdParam == null) {
            response.sendRedirect(request.getContextPath() + "/user/dashboard");
            return;
        }

        try {
            int attemptId = Integer.parseInt(attemptIdParam);
            UserExamAttempt attempt = attemptDAO.getAttemptById(attemptId);
            
            HttpSession session = request.getSession();
            User user = (User) session.getAttribute("user");

            if (attempt == null || attempt.getUserId() != user.getId()) {
                response.sendRedirect(request.getContextPath() + "/user/dashboard");
                return;
            }

            // If already submitted, redirect to result
            if (!"IN_PROGRESS".equals(attempt.getStatus())) {
                response.sendRedirect(request.getContextPath() + "/user/exam/result?attemptId=" + attemptId);
                return;
            }

            Exam exam = examDAO.getExamById(attempt.getExamId());
            List<Question> questions = questionDAO.getQuestionsByExamId(exam.getId());
            System.out.println("[AuraExam Log] Questions loaded for exam: " + exam.getTitle() + ", count: " + questions.size());

            // Calculate remaining time
            long startMillis = attempt.getStartTime().getTime();
            long nowMillis = System.currentTimeMillis();
            long totalSeconds = exam.getDurationMinutes() * 60L;
            long elapsedSeconds = (nowMillis - startMillis) / 1000;
            long remainingSeconds = totalSeconds - elapsedSeconds;

            if (remainingSeconds <= 0) {
                // Auto-submit from server side since time has elapsed!
                performSubmission(attemptId, "TIMED_OUT");
                response.sendRedirect(request.getContextPath() + "/user/exam/result?attemptId=" + attemptId);
                return;
            }

            // Fetch saved answers
            Map<Integer, Integer> savedAnswers = attemptDAO.getAnswersForAttempt(attemptId);

            request.setAttribute("attempt", attempt);
            request.setAttribute("exam", exam);
            request.setAttribute("questions", questions);
            request.setAttribute("savedAnswers", savedAnswers);
            request.setAttribute("remainingSeconds", remainingSeconds);

            request.getRequestDispatcher("/WEB-INF/views/user/exam.jsp").forward(request, response);
        } catch (NumberFormatException e) {
            response.sendRedirect(request.getContextPath() + "/user/dashboard");
        }
    }

    private void saveAnswerAjax(HttpServletRequest request, HttpServletResponse response) 
            throws IOException {
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");

        String attemptIdParam = request.getParameter("attemptId");
        String questionIdParam = request.getParameter("questionId");
        String selectedOptionIdParam = request.getParameter("selectedOptionId");

        Map<String, Object> jsonResponse = new HashMap<>();

        try {
            int attemptId = Integer.parseInt(attemptIdParam);
            int questionId = Integer.parseInt(questionIdParam);
            Integer selectedOptionId = null;

            if (selectedOptionIdParam != null && !selectedOptionIdParam.trim().isEmpty() && !selectedOptionIdParam.equals("null")) {
                selectedOptionId = Integer.parseInt(selectedOptionIdParam);
            }

            // Check authorization
            UserExamAttempt attempt = attemptDAO.getAttemptById(attemptId);
            HttpSession session = request.getSession();
            User user = (User) session.getAttribute("user");

            if (attempt != null && attempt.getUserId() == user.getId() && "IN_PROGRESS".equals(attempt.getStatus())) {
                boolean success = attemptDAO.saveAnswer(attemptId, questionId, selectedOptionId);
                jsonResponse.put("success", success);
            } else {
                jsonResponse.put("success", false);
                jsonResponse.put("message", "Unauthorized or exam already completed.");
            }
        } catch (NumberFormatException e) {
            jsonResponse.put("success", false);
            jsonResponse.put("message", "Invalid parameter formats.");
        }

        response.getWriter().write(new Gson().toJson(jsonResponse));
    }

    private void submitExam(HttpServletRequest request, HttpServletResponse response) 
            throws IOException {
        String attemptIdParam = request.getParameter("attemptId");
        String source = request.getParameter("source"); // "timeout" or "manual"
        
        if (attemptIdParam == null) {
            response.sendRedirect(request.getContextPath() + "/user/dashboard");
            return;
        }

        try {
            int attemptId = Integer.parseInt(attemptIdParam);
            UserExamAttempt attempt = attemptDAO.getAttemptById(attemptId);
            HttpSession session = request.getSession();
            User user = (User) session.getAttribute("user");

            if (attempt == null || attempt.getUserId() != user.getId()) {
                response.sendRedirect(request.getContextPath() + "/user/dashboard");
                return;
            }

            if ("IN_PROGRESS".equals(attempt.getStatus())) {
                String status = "timeout".equalsIgnoreCase(source) ? "TIMED_OUT" : "SUBMITTED";
                performSubmission(attemptId, status);
            }

            response.sendRedirect(request.getContextPath() + "/user/exam/result?attemptId=" + attemptId);
        } catch (NumberFormatException e) {
            response.sendRedirect(request.getContextPath() + "/user/dashboard");
        }
    }

    private void performSubmission(int attemptId, String status) {
        UserExamAttempt attempt = attemptDAO.getAttemptById(attemptId);
        if (attempt == null || !"IN_PROGRESS".equals(attempt.getStatus())) {
            return;
        }

        Exam exam = examDAO.getExamById(attempt.getExamId());
        List<Question> questions = questionDAO.getQuestionsByExamId(exam.getId());
        Map<Integer, Integer> answers = attemptDAO.getAnswersForAttempt(attemptId);

        int totalQuestions = questions.size();
        int correctAnswers = 0;
        int maxMarks = 0;
        int score = 0;

        for (Question q : questions) {
            maxMarks += q.getMarks();
            Integer selectedOptionId = answers.get(q.getId());
            
            // Check if selected option is correct
            if (selectedOptionId != null) {
                for (Option opt : q.getOptions()) {
                    if (opt.getId() == selectedOptionId && opt.isCorrect()) {
                        correctAnswers++;
                        score += q.getMarks();
                        break;
                    }
                }
            }
        }

        double percentage = maxMarks > 0 ? ((double) score / maxMarks) * 100.0 : 0.0;
        String passStatus = percentage >= exam.getPassPercentage() ? "PASS" : "FAIL";

        // Save Attempt Submission Status
        attemptDAO.submitAttempt(attemptId, status);

        // Save Evaluation Result
        Result result = new Result();
        result.setAttemptId(attemptId);
        result.setTotalQuestions(totalQuestions);
        result.setCorrectAnswers(correctAnswers);
        result.setScore(score);
        result.setPercentage(percentage);
        result.setStatus(passStatus);
        
        attemptDAO.createResult(result);
        System.out.println("[AuraExam Log] Exam attemptId: " + attemptId + " submitted with status: " + status + ". Evaluation score: " + score + "/" + maxMarks + " (" + percentage + "%), status: " + passStatus);
    }

    private void showResult(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        String attemptIdParam = request.getParameter("attemptId");
        if (attemptIdParam == null) {
            response.sendRedirect(request.getContextPath() + "/user/dashboard");
            return;
        }

        try {
            int attemptId = Integer.parseInt(attemptIdParam);
            UserExamAttempt attempt = attemptDAO.getAttemptById(attemptId);
            
            HttpSession session = request.getSession();
            User user = (User) session.getAttribute("user");

            if (attempt == null || attempt.getUserId() != user.getId()) {
                response.sendRedirect(request.getContextPath() + "/user/dashboard");
                return;
            }

            // Ensure evaluation has run (fallback if direct GET access prior to process complete)
            if ("IN_PROGRESS".equals(attempt.getStatus())) {
                performSubmission(attemptId, "SUBMITTED");
            }

            Result result = attemptDAO.getResultByAttemptId(attemptId);
            Exam exam = examDAO.getExamById(attempt.getExamId());
            List<Question> questions = questionDAO.getQuestionsByExamId(exam.getId());
            Map<Integer, Integer> userAnswers = attemptDAO.getAnswersForAttempt(attemptId);

            request.setAttribute("attempt", attempt);
            request.setAttribute("result", result);
            request.setAttribute("exam", exam);
            request.setAttribute("questions", questions);
            request.setAttribute("userAnswers", userAnswers);

            request.getRequestDispatcher("/WEB-INF/views/user/result.jsp").forward(request, response);
        } catch (NumberFormatException e) {
            response.sendRedirect(request.getContextPath() + "/user/dashboard");
        }
    }
}
