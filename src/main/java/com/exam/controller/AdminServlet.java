package com.exam.controller;

import com.exam.dao.*;
import com.exam.model.*;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import jakarta.servlet.http.Part;

import java.io.BufferedReader;
import java.io.InputStream;
import java.io.InputStreamReader;
import java.io.IOException;
import java.io.OutputStream;
import java.sql.Timestamp;
import java.text.ParseException;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.List;

import org.apache.poi.ss.usermodel.*;
import org.apache.poi.xssf.usermodel.XSSFWorkbook;
import org.mindrot.jbcrypt.BCrypt;

import com.lowagie.text.Document;
import com.lowagie.text.DocumentException;
import com.lowagie.text.Font;
import com.lowagie.text.FontFactory;
import com.lowagie.text.Paragraph;
import com.lowagie.text.Phrase;
import com.lowagie.text.pdf.PdfPCell;
import com.lowagie.text.pdf.PdfPTable;
import com.lowagie.text.pdf.PdfWriter;

@WebServlet(urlPatterns = {
    "/admin/dashboard",
    "/admin/exams",
    "/admin/exams/add",
    "/admin/exams/edit",
    "/admin/exams/delete",
    "/admin/exams/clone",
    "/admin/exams/status",
    "/admin/questions",
    "/admin/questions/add",
    "/admin/questions/edit",
    "/admin/questions/delete",
    "/admin/questions/upload",
    "/admin/results",
    "/admin/results/export",
    "/admin/results/recalculate",
    "/admin/users",
    "/admin/users/delete",
    "/admin/users/edit",
    "/admin/users/status"
})
@MultipartConfig(
    fileSizeThreshold = 1024 * 1024 * 1, // 1 MB
    maxFileSize = 1024 * 1024 * 10,      // 10 MB
    maxRequestSize = 1024 * 1024 * 100   // 100 MB
)
public class AdminServlet extends HttpServlet {
    private final UserDAO userDAO = new UserDAO();
    private final ExamDAO examDAO = new ExamDAO();
    private final QuestionDAO questionDAO = new QuestionDAO();
    private final AttemptDAO attemptDAO = new AttemptDAO();
    private final AdminDAO adminDAO = new AdminDAO();
    private final ActivityLogDAO activityLogDAO = new ActivityLogDAO();

    @Override
    public void init() throws ServletException {
        super.init();
        adminDAO.ensureDefaultAdmin();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        String path = request.getServletPath();

        if ("/admin/dashboard".equals(path)) {
            renderDashboard(request, response);
        } else if ("/admin/exams".equals(path)) {
            renderExams(request, response);
        } else if ("/admin/questions".equals(path)) {
            renderQuestions(request, response);
        } else if ("/admin/results".equals(path)) {
            renderResults(request, response);
        } else if ("/admin/results/export".equals(path)) {
            handleExportResults(request, response);
        } else if ("/admin/users".equals(path)) {
            renderUsers(request, response);
        } else {
            response.sendRedirect(request.getContextPath() + "/admin/dashboard");
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        String path = request.getServletPath();

        if ("/admin/exams/add".equals(path)) {
            handleAddExam(request, response);
        } else if ("/admin/exams/edit".equals(path)) {
            handleEditExam(request, response);
        } else if ("/admin/exams/delete".equals(path)) {
            handleDeleteExam(request, response);
        } else if ("/admin/exams/clone".equals(path)) {
            handleCloneExam(request, response);
        } else if ("/admin/exams/status".equals(path)) {
            handleExamStatus(request, response);
        } else if ("/admin/questions/add".equals(path)) {
            handleAddQuestion(request, response);
        } else if ("/admin/questions/edit".equals(path)) {
            handleEditQuestion(request, response);
        } else if ("/admin/questions/delete".equals(path)) {
            handleDeleteQuestion(request, response);
        } else if ("/admin/questions/upload".equals(path)) {
            handleUploadQuestions(request, response);
        } else if ("/admin/results/recalculate".equals(path)) {
            handleRecalculateScore(request, response);
        } else if ("/admin/users/delete".equals(path)) {
            handleDeleteUser(request, response);
        } else if ("/admin/users/edit".equals(path)) {
            handleEditUser(request, response);
        } else if ("/admin/users/status".equals(path)) {
            handleUserStatus(request, response);
        } else {
            response.sendRedirect(request.getContextPath() + "/admin/dashboard");
        }
    }

    private void renderDashboard(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        examDAO.updateExamStatuses();
        
        List<User> users = userDAO.getAllUsers();
        List<Exam> exams = examDAO.getAllExams();
        List<Result> results = attemptDAO.getAllResults();

        int totalUsers = users.size();
        int totalExams = exams.size();
        int totalAttempts = results.size();
        
        long activeExams = exams.stream().filter(e -> "ACTIVE".equalsIgnoreCase(e.getStatus())).count();
        long completedExams = exams.stream().filter(e -> "COMPLETED".equalsIgnoreCase(e.getStatus())).count();
        long pendingEvaluations = 0; // Auto-graded system
        
        long passCount = results.stream().filter(r -> "PASS".equalsIgnoreCase(r.getStatus())).count();
        double passRate = totalAttempts > 0 ? ((double) passCount / totalAttempts) * 100.0 : 0.0;

        double averageScore = results.stream().mapToDouble(Result::getScore).average().orElse(0.0);
        String topPerformer = results.stream()
                .max((r1, r2) -> Double.compare(r1.getScore(), r2.getScore()))
                .map(Result::getUserName)
                .orElse("N/A");

        request.setAttribute("totalUsers", totalUsers);
        request.setAttribute("totalExams", totalExams);
        request.setAttribute("totalAttempts", totalAttempts);
        request.setAttribute("activeExams", activeExams);
        request.setAttribute("completedExams", completedExams);
        request.setAttribute("pendingEvaluations", pendingEvaluations);
        request.setAttribute("passRate", passRate);
        request.setAttribute("averageScore", averageScore);
        request.setAttribute("topPerformer", topPerformer);
        request.setAttribute("recentResults", results.size() > 5 ? results.subList(0, 5) : results);
        
        List<ActivityLog> logs = activityLogDAO.getRecentLogs(10);
        request.setAttribute("activityLogs", logs);

        request.getRequestDispatcher("/WEB-INF/views/admin/dashboard.jsp").forward(request, response);
    }

    private void renderExams(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        examDAO.updateExamStatuses();
        List<Exam> exams = examDAO.getAllExams();
        request.setAttribute("exams", exams);
        request.getRequestDispatcher("/WEB-INF/views/admin/exams.jsp").forward(request, response);
    }

    private void renderQuestions(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        String examIdParam = request.getParameter("examId");
        if (examIdParam == null) {
            response.sendRedirect(request.getContextPath() + "/admin/exams");
            return;
        }

        try {
            int examId = Integer.parseInt(examIdParam);
            Exam exam = examDAO.getExamById(examId);
            if (exam == null) {
                response.sendRedirect(request.getContextPath() + "/admin/exams");
                return;
            }

            List<Question> questions = questionDAO.getQuestionsByExamId(examId);
            request.setAttribute("exam", exam);
            request.setAttribute("questions", questions);
            request.getRequestDispatcher("/WEB-INF/views/admin/questions.jsp").forward(request, response);
        } catch (NumberFormatException e) {
            response.sendRedirect(request.getContextPath() + "/admin/exams");
        }
    }

    private void renderResults(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        List<Result> results = attemptDAO.getAllResults();
        request.setAttribute("results", results);
        request.getRequestDispatcher("/WEB-INF/views/admin/results.jsp").forward(request, response);
    }

    private void renderUsers(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        List<User> users = userDAO.getAllUsers();
        request.setAttribute("users", users);
        request.getRequestDispatcher("/WEB-INF/views/admin/users.jsp").forward(request, response);
    }

    private void handleAddExam(HttpServletRequest request, HttpServletResponse response) 
            throws IOException {
        String title = request.getParameter("title");
        String description = request.getParameter("description");
        String subject = request.getParameter("subject");
        String durationParam = request.getParameter("durationMinutes");
        String totalMarksParam = request.getParameter("totalMarks");
        String passingMarksParam = request.getParameter("passingMarks");
        String passPercentageParam = request.getParameter("passPercentage");
        String instructions = request.getParameter("instructions");
        String startTimeStr = request.getParameter("startTime");
        String endTimeStr = request.getParameter("endTime");

        HttpSession session = request.getSession();

        if (title == null || title.trim().isEmpty() ||
            durationParam == null || durationParam.trim().isEmpty() ||
            passPercentageParam == null || passPercentageParam.trim().isEmpty()) {
            session.setAttribute("errorMessage", "All exam fields are required!");
            response.sendRedirect(request.getContextPath() + "/admin/exams");
            return;
        }

        try {
            int duration = Integer.parseInt(durationParam.trim());
            int totalMarks = totalMarksParam != null && !totalMarksParam.trim().isEmpty() ? Integer.parseInt(totalMarksParam.trim()) : 100;
            int passingMarks = passingMarksParam != null && !passingMarksParam.trim().isEmpty() ? Integer.parseInt(passingMarksParam.trim()) : 40;
            double passPercent = passPercentageParam != null && !passPercentageParam.trim().isEmpty() ? Double.parseDouble(passPercentageParam.trim()) : 40.0;

            Exam exam = new Exam();
            exam.setTitle(title.trim());
            exam.setDescription(description != null ? description.trim() : "");
            exam.setSubject(subject != null ? subject.trim() : "");
            exam.setDurationMinutes(duration);
            exam.setTotalMarks(totalMarks);
            exam.setPassingMarks(passingMarks);
            exam.setPassPercentage(passPercent);
            exam.setInstructions(instructions != null ? instructions.trim() : "");
            exam.setPassPercentage(passPercent);
            
            if (startTimeStr != null && !startTimeStr.trim().isEmpty()) {
                exam.setStartTime(Timestamp.valueOf(startTimeStr.replace("T", " ") + (startTimeStr.length() == 16 ? ":00" : "")));
            }
            if (endTimeStr != null && !endTimeStr.trim().isEmpty()) {
                exam.setEndTime(Timestamp.valueOf(endTimeStr.replace("T", " ") + (endTimeStr.length() == 16 ? ":00" : "")));
            }

            if (examDAO.createExam(exam)) {
                session.setAttribute("successMessage", "Exam created successfully!");
            } else {
                session.setAttribute("errorMessage", "Failed to create exam. Database error.");
            }
        } catch (NumberFormatException e) {
            session.setAttribute("errorMessage", "Invalid format for duration or passing score.");
        }
        response.sendRedirect(request.getContextPath() + "/admin/exams");
    }

    private void handleEditExam(HttpServletRequest request, HttpServletResponse response) 
            throws IOException {
        String idParam = request.getParameter("examId");
        String title = request.getParameter("title");
        String description = request.getParameter("description");
        String subject = request.getParameter("subject");
        String durationParam = request.getParameter("durationMinutes");
        String totalMarksParam = request.getParameter("totalMarks");
        String passingMarksParam = request.getParameter("passingMarks");
        String passPercentageParam = request.getParameter("passPercentage");
        String instructions = request.getParameter("instructions");
        String startTimeStr = request.getParameter("startTime");
        String endTimeStr = request.getParameter("endTime");

        HttpSession session = request.getSession();

        if (idParam == null || title == null || title.trim().isEmpty() ||
            durationParam == null || durationParam.trim().isEmpty()) {
            session.setAttribute("errorMessage", "Title and Duration are required!");
            response.sendRedirect(request.getContextPath() + "/admin/exams");
            return;
        }

        try {
            int id = Integer.parseInt(idParam.trim());
            int duration = Integer.parseInt(durationParam.trim());
            int totalMarks = totalMarksParam != null && !totalMarksParam.trim().isEmpty() ? Integer.parseInt(totalMarksParam.trim()) : 100;
            int passingMarks = passingMarksParam != null && !passingMarksParam.trim().isEmpty() ? Integer.parseInt(passingMarksParam.trim()) : 40;
            double passPercent = passPercentageParam != null && !passPercentageParam.trim().isEmpty() ? Double.parseDouble(passPercentageParam.trim()) : 40.0;

            Exam exam = examDAO.getExamById(id);
            if (exam != null) {
                exam.setTitle(title.trim());
                exam.setDescription(description != null ? description.trim() : "");
                exam.setSubject(subject != null ? subject.trim() : "");
                exam.setDurationMinutes(duration);
                exam.setTotalMarks(totalMarks);
                exam.setPassingMarks(passingMarks);
                exam.setPassPercentage(passPercent);
                exam.setInstructions(instructions != null ? instructions.trim() : "");

                if (startTimeStr != null && !startTimeStr.trim().isEmpty()) {
                    exam.setStartTime(Timestamp.valueOf(startTimeStr.replace("T", " ") + (startTimeStr.length() == 16 ? ":00" : "")));
                } else {
                    exam.setStartTime(null);
                }
                if (endTimeStr != null && !endTimeStr.trim().isEmpty()) {
                    exam.setEndTime(Timestamp.valueOf(endTimeStr.replace("T", " ") + (endTimeStr.length() == 16 ? ":00" : "")));
                } else {
                    exam.setEndTime(null);
                }

                if (examDAO.updateExam(exam)) {
                    session.setAttribute("successMessage", "Exam updated successfully!");
                } else {
                    session.setAttribute("errorMessage", "Failed to update exam.");
                }
            }
        } catch (NumberFormatException e) {
            session.setAttribute("errorMessage", "Invalid data input formats.");
        }
        response.sendRedirect(request.getContextPath() + "/admin/exams");
    }

    private void handleDeleteExam(HttpServletRequest request, HttpServletResponse response) 
            throws IOException {
        String idParam = request.getParameter("examId");
        HttpSession session = request.getSession();

        if (idParam != null) {
            try {
                int id = Integer.parseInt(idParam.trim());
                if (examDAO.deleteExam(id)) {
                    session.setAttribute("successMessage", "Exam deleted successfully!");
                } else {
                    session.setAttribute("errorMessage", "Failed to delete exam.");
                }
            } catch (NumberFormatException e) {
                session.setAttribute("errorMessage", "Invalid exam ID format.");
            }
        }
        response.sendRedirect(request.getContextPath() + "/admin/exams");
    }

    private void handleCloneExam(HttpServletRequest request, HttpServletResponse response) 
            throws IOException {
        String idParam = request.getParameter("examId");
        HttpSession session = request.getSession();

        if (idParam != null) {
            try {
                int id = Integer.parseInt(idParam.trim());
                Exam original = examDAO.getExamById(id);
                if (original != null) {
                    Exam clone = new Exam();
                    clone.setTitle(original.getTitle() + " (Copy)");
                    clone.setDescription(original.getDescription());
                    clone.setSubject(original.getSubject());
                    clone.setDurationMinutes(original.getDurationMinutes());
                    clone.setTotalMarks(original.getTotalMarks());
                    clone.setPassingMarks(original.getPassingMarks());
                    clone.setPassPercentage(original.getPassPercentage());
                    clone.setInstructions(original.getInstructions());
                    clone.setStatus("DRAFT");
                    clone.setStartTime(original.getStartTime());
                    clone.setEndTime(original.getEndTime());
                    
                    if (examDAO.createExam(clone)) {
                        List<Question> questions = questionDAO.getQuestionsByExamId(id);
                        for (Question q : questions) {
                            Question qClone = new Question();
                            qClone.setExamId(clone.getId());
                            qClone.setQuestionText(q.getQuestionText());
                            qClone.setMarks(q.getMarks());
                            qClone.setOptions(q.getOptions());
                            questionDAO.createQuestion(qClone); // This already handles option saving
                        }
                        session.setAttribute("successMessage", "Exam cloned successfully as Draft!");
                    } else {
                        session.setAttribute("errorMessage", "Failed to clone exam.");
                    }
                } else {
                    session.setAttribute("errorMessage", "Original exam not found.");
                }
            } catch (NumberFormatException e) {
                session.setAttribute("errorMessage", "Invalid exam ID format.");
            }
        }
        response.sendRedirect(request.getContextPath() + "/admin/exams");
    }

    private void handleAddQuestion(HttpServletRequest request, HttpServletResponse response) 
            throws IOException {
        String examIdParam = request.getParameter("examId");
        String questionText = request.getParameter("questionText");
        String marksParam = request.getParameter("marks");
        String optionA = request.getParameter("optionA");
        String optionB = request.getParameter("optionB");
        String optionC = request.getParameter("optionC");
        String optionD = request.getParameter("optionD");
        String correctOption = request.getParameter("correctOption"); // 'A', 'B', 'C', 'D'

        HttpSession session = request.getSession();

        if (examIdParam == null || questionText == null || questionText.trim().isEmpty() ||
            marksParam == null || marksParam.trim().isEmpty() ||
            optionA == null || optionA.trim().isEmpty() ||
            optionB == null || optionB.trim().isEmpty() ||
            optionC == null || optionC.trim().isEmpty() ||
            optionD == null || optionD.trim().isEmpty() ||
            correctOption == null) {
            session.setAttribute("errorMessage", "All question and option fields are required!");
            response.sendRedirect(request.getContextPath() + "/admin/questions?examId=" + examIdParam);
            return;
        }

        try {
            int examId = Integer.parseInt(examIdParam.trim());
            int marks = Integer.parseInt(marksParam.trim());

            Question q = new Question();
            q.setExamId(examId);
            q.setQuestionText(questionText.trim());
            q.setMarks(marks);

            List<Option> options = new ArrayList<>();
            options.add(new Option(0, 0, optionA.trim(), 'A', "A".equalsIgnoreCase(correctOption)));
            options.add(new Option(0, 0, optionB.trim(), 'B', "B".equalsIgnoreCase(correctOption)));
            options.add(new Option(0, 0, optionC.trim(), 'C', "C".equalsIgnoreCase(correctOption)));
            options.add(new Option(0, 0, optionD.trim(), 'D', "D".equalsIgnoreCase(correctOption)));
            q.setOptions(options);

            if (questionDAO.createQuestion(q)) {
                session.setAttribute("successMessage", "Question added successfully!");
            } else {
                session.setAttribute("errorMessage", "Failed to add question.");
            }
        } catch (NumberFormatException e) {
            session.setAttribute("errorMessage", "Invalid numbers provided for marks.");
        }
        response.sendRedirect(request.getContextPath() + "/admin/questions?examId=" + examIdParam);
    }

    private void handleEditQuestion(HttpServletRequest request, HttpServletResponse response) 
            throws IOException {
        String examIdParam = request.getParameter("examId");
        String questionIdParam = request.getParameter("questionId");
        String questionText = request.getParameter("questionText");
        String marksParam = request.getParameter("marks");
        String optionA = request.getParameter("optionA");
        String optionB = request.getParameter("optionB");
        String optionC = request.getParameter("optionC");
        String optionD = request.getParameter("optionD");
        String correctOption = request.getParameter("correctOption");

        HttpSession session = request.getSession();

        if (examIdParam == null || questionIdParam == null || questionText == null || questionText.trim().isEmpty() ||
            marksParam == null || marksParam.trim().isEmpty() ||
            optionA == null || optionA.trim().isEmpty() ||
            optionB == null || optionB.trim().isEmpty() ||
            optionC == null || optionC.trim().isEmpty() ||
            optionD == null || optionD.trim().isEmpty() ||
            correctOption == null) {
            session.setAttribute("errorMessage", "All fields are required to update a question!");
            response.sendRedirect(request.getContextPath() + "/admin/questions?examId=" + examIdParam);
            return;
        }

        try {
            int qId = Integer.parseInt(questionIdParam.trim());
            int examId = Integer.parseInt(examIdParam.trim());
            int marks = Integer.parseInt(marksParam.trim());

            Question q = questionDAO.getQuestionById(qId);
            if (q != null) {
                q.setQuestionText(questionText.trim());
                q.setMarks(marks);

                List<Option> options = new ArrayList<>();
                options.add(new Option(0, qId, optionA.trim(), 'A', "A".equalsIgnoreCase(correctOption)));
                options.add(new Option(0, qId, optionB.trim(), 'B', "B".equalsIgnoreCase(correctOption)));
                options.add(new Option(0, qId, optionC.trim(), 'C', "C".equalsIgnoreCase(correctOption)));
                options.add(new Option(0, qId, optionD.trim(), 'D', "D".equalsIgnoreCase(correctOption)));
                q.setOptions(options);

                if (questionDAO.updateQuestion(q)) {
                    session.setAttribute("successMessage", "Question updated successfully!");
                } else {
                    session.setAttribute("errorMessage", "Failed to update question.");
                }
            }
        } catch (NumberFormatException e) {
            session.setAttribute("errorMessage", "Invalid numeric formats.");
        }
        response.sendRedirect(request.getContextPath() + "/admin/questions?examId=" + examIdParam);
    }

    private void handleDeleteQuestion(HttpServletRequest request, HttpServletResponse response) 
            throws IOException {
        String examIdParam = request.getParameter("examId");
        String qIdParam = request.getParameter("questionId");
        HttpSession session = request.getSession();

        if (qIdParam != null) {
            try {
                int qId = Integer.parseInt(qIdParam.trim());
                if (questionDAO.deleteQuestion(qId)) {
                    session.setAttribute("successMessage", "Question deleted successfully!");
                } else {
                    session.setAttribute("errorMessage", "Failed to delete question.");
                }
            } catch (NumberFormatException e) {
                session.setAttribute("errorMessage", "Invalid question ID.");
            }
        }
        response.sendRedirect(request.getContextPath() + "/admin/questions?examId=" + examIdParam);
    }

    private void handleDeleteUser(HttpServletRequest request, HttpServletResponse response) 
            throws IOException {
        String idParam = request.getParameter("userId");
        HttpSession session = request.getSession();

        if (idParam != null) {
            try {
                int id = Integer.parseInt(idParam.trim());
                if (userDAO.deleteUser(id)) {
                    session.setAttribute("successMessage", "Candidate account deleted successfully.");
                } else {
                    session.setAttribute("errorMessage", "Failed to delete candidate account.");
                }
            } catch (NumberFormatException e) {
                session.setAttribute("errorMessage", "Invalid user ID format.");
            }
        }
        response.sendRedirect(request.getContextPath() + "/admin/users");
    }

    private void handleEditUser(HttpServletRequest request, HttpServletResponse response) 
            throws IOException {
        String idParam = request.getParameter("userId");
        String name = request.getParameter("fullName");
        String email = request.getParameter("email");
        String phone = request.getParameter("phone");
        String enrollmentNo = request.getParameter("enrollmentNo");
        String department = request.getParameter("department");
        String password = request.getParameter("password");
        HttpSession session = request.getSession();

        if (idParam != null && name != null && email != null && phone != null) {
            try {
                int id = Integer.parseInt(idParam.trim());
                User user = userDAO.getUserById(id);
                if (user != null) {
                    if (!user.getEmail().equalsIgnoreCase(email) && !userDAO.isEmailUnique(email, id)) {
                        session.setAttribute("errorMessage", "Email is already in use by another user.");
                    } else {
                        user.setName(name.trim());
                        user.setEmail(email.trim());
                        user.setPhone(phone.trim());
                        user.setEnrollmentNo(enrollmentNo != null ? enrollmentNo.trim() : "");
                        user.setDepartment(department != null ? department.trim() : "");
                        
                        if (userDAO.updateUser(user)) {
                            if (password != null && !password.trim().isEmpty()) {
                                String hashed = BCrypt.hashpw(password.trim(), BCrypt.gensalt(12));
                                userDAO.updatePassword(id, hashed);
                            }
                            session.setAttribute("successMessage", "Candidate details updated successfully.");
                        } else {
                            session.setAttribute("errorMessage", "Failed to update candidate details.");
                        }
                    }
                }
            } catch (NumberFormatException e) {
                session.setAttribute("errorMessage", "Invalid user ID format.");
            }
        }
        response.sendRedirect(request.getContextPath() + "/admin/users");
    }

    private void handleUserStatus(HttpServletRequest request, HttpServletResponse response) 
            throws IOException {
        String idParam = request.getParameter("userId");
        String status = request.getParameter("status");
        HttpSession session = request.getSession();

        if (idParam != null && status != null) {
            try {
                int id = Integer.parseInt(idParam.trim());
                if (userDAO.updateUserStatus(id, status)) {
                    session.setAttribute("successMessage", "Candidate status updated to " + status);
                } else {
                    session.setAttribute("errorMessage", "Failed to update candidate status.");
                }
            } catch (NumberFormatException e) {
                session.setAttribute("errorMessage", "Invalid user ID.");
            }
        }
        response.sendRedirect(request.getContextPath() + "/admin/users");
    }

    private void handleExamStatus(HttpServletRequest request, HttpServletResponse response) 
            throws IOException {
        String idParam = request.getParameter("examId");
        String status = request.getParameter("status");
        HttpSession session = request.getSession();

        if (idParam != null && status != null) {
            try {
                int id = Integer.parseInt(idParam.trim());
                if (examDAO.updateExamStatus(id, status)) {
                    session.setAttribute("successMessage", "Exam status updated to " + status);
                } else {
                    session.setAttribute("errorMessage", "Failed to update exam status.");
                }
            } catch (NumberFormatException e) {
                session.setAttribute("errorMessage", "Invalid exam ID.");
            }
        }
        response.sendRedirect(request.getContextPath() + "/admin/exams");
    }

    private void handleUploadQuestions(HttpServletRequest request, HttpServletResponse response) 
            throws IOException {
        String examIdParam = request.getParameter("examId");
        HttpSession session = request.getSession();

        if (examIdParam == null) {
            session.setAttribute("errorMessage", "Exam ID is missing.");
            response.sendRedirect(request.getContextPath() + "/admin/exams");
            return;
        }

        try {
            int examId = Integer.parseInt(examIdParam.trim());
            Part filePart = request.getPart("csvFile");
            if (filePart == null || filePart.getSize() == 0) {
                session.setAttribute("errorMessage", "No file uploaded.");
                response.sendRedirect(request.getContextPath() + "/admin/questions?examId=" + examId);
                return;
            }

            int successCount = 0;
            int errorCount = 0;
            try (InputStream fileContent = filePart.getInputStream();
                 BufferedReader reader = new BufferedReader(new InputStreamReader(fileContent))) {
                
                String line;
                boolean isFirstLine = true;
                while ((line = reader.readLine()) != null) {
                    if (isFirstLine) { // Skip header
                        isFirstLine = false;
                        continue;
                    }
                    if (line.trim().isEmpty()) continue;
                    
                    // Simple CSV parsing (assumes no commas inside quotes for this basic implementation)
                    String[] data = line.split(",(?=(?:[^\"]*\"[^\"]*\")*[^\"]*$)");
                    if (data.length >= 7) {
                        try {
                            Question q = new Question();
                            q.setExamId(examId);
                            q.setQuestionText(data[0].replace("\"", "").trim());
                            q.setOptionA(data[1].replace("\"", "").trim());
                            q.setOptionB(data[2].replace("\"", "").trim());
                            q.setOptionC(data[3].replace("\"", "").trim());
                            q.setOptionD(data[4].replace("\"", "").trim());
                            q.setCorrectOption(data[5].replace("\"", "").trim().toUpperCase());
                            q.setMarks(Integer.parseInt(data[6].replace("\"", "").trim()));
                            
                            if (questionDAO.addQuestion(q)) {
                                successCount++;
                            } else {
                                errorCount++;
                            }
                        } catch (Exception e) {
                            errorCount++;
                        }
                    } else {
                        errorCount++;
                    }
                }
            }
            
            session.setAttribute("successMessage", "Bulk upload complete: " + successCount + " imported, " + errorCount + " failed.");
            response.sendRedirect(request.getContextPath() + "/admin/questions?examId=" + examId);
            
        } catch (Exception e) {
            session.setAttribute("errorMessage", "Error uploading file: " + e.getMessage());
            response.sendRedirect(request.getContextPath() + "/admin/exams");
        }
    }

    private void handleExportResults(HttpServletRequest request, HttpServletResponse response) 
            throws IOException {
        String format = request.getParameter("format");
        if (format == null) format = "csv";

        List<com.exam.model.Attempt> attempts = attemptDAO.getAllAttempts();

        if ("excel".equalsIgnoreCase(format)) {
            response.setContentType("application/vnd.openxmlformats-officedocument.spreadsheetml.sheet");
            response.setHeader("Content-Disposition", "attachment; filename=\"exam_results.xlsx\"");
            
            try (XSSFWorkbook workbook = new XSSFWorkbook(); OutputStream out = response.getOutputStream()) {
                Sheet sheet = workbook.createSheet("Exam Results");
                
                Row headerRow = sheet.createRow(0);
                String[] columns = {"Attempt ID", "Candidate Name", "Exam Title", "Score", "Percentage", "Result", "Date"};
                for (int i = 0; i < columns.length; i++) {
                    Cell cell = headerRow.createCell(i);
                    cell.setCellValue(columns[i]);
                }
                
                int rowNum = 1;
                for (com.exam.model.Attempt a : attempts) {
                    User user = userDAO.getUserById(a.getUserId());
                    com.exam.model.Exam exam = examDAO.getExamById(a.getExamId());
                    
                    Row row = sheet.createRow(rowNum++);
                    row.createCell(0).setCellValue(a.getId());
                    row.createCell(1).setCellValue(user != null ? user.getName() : "Unknown");
                    row.createCell(2).setCellValue(exam != null ? exam.getTitle() : "Unknown");
                    row.createCell(3).setCellValue(a.getScore() + "/" + (int)a.getTotalMarks());
                    row.createCell(4).setCellValue(String.format("%.2f%%", a.getPercentage()));
                    row.createCell(5).setCellValue(a.isPassed() ? "PASS" : "FAIL");
                    row.createCell(6).setCellValue(a.getAttemptDate() != null ? new SimpleDateFormat("yyyy-MM-dd HH:mm").format(a.getAttemptDate()) : "");
                }
                workbook.write(out);
            }
        } else if ("pdf".equalsIgnoreCase(format)) {
            response.setContentType("application/pdf");
            response.setHeader("Content-Disposition", "attachment; filename=\"exam_results.pdf\"");
            
            try (OutputStream out = response.getOutputStream()) {
                Document document = new Document();
                PdfWriter.getInstance(document, out);
                document.open();
                
                Font titleFont = FontFactory.getFont(FontFactory.HELVETICA_BOLD, 18);
                Paragraph title = new Paragraph("Exam Results Report", titleFont);
                title.setAlignment(com.lowagie.text.Element.ALIGN_CENTER);
                title.setSpacingAfter(20);
                document.add(title);
                
                PdfPTable table = new PdfPTable(7);
                table.setWidthPercentage(100);
                
                String[] headers = {"ID", "Name", "Exam", "Score", "%", "Result", "Date"};
                for (String header : headers) {
                    PdfPCell cell = new PdfPCell(new Phrase(header, FontFactory.getFont(FontFactory.HELVETICA_BOLD, 12)));
                    cell.setHorizontalAlignment(com.lowagie.text.Element.ALIGN_CENTER);
                    table.addCell(cell);
                }
                
                Font rowFont = FontFactory.getFont(FontFactory.HELVETICA, 10);
                for (com.exam.model.Attempt a : attempts) {
                    User user = userDAO.getUserById(a.getUserId());
                    com.exam.model.Exam exam = examDAO.getExamById(a.getExamId());
                    
                    table.addCell(new Phrase(String.valueOf(a.getId()), rowFont));
                    table.addCell(new Phrase(user != null ? user.getName() : "Unknown", rowFont));
                    table.addCell(new Phrase(exam != null ? exam.getTitle() : "Unknown", rowFont));
                    table.addCell(new Phrase(a.getScore() + "/" + (int)a.getTotalMarks(), rowFont));
                    table.addCell(new Phrase(String.format("%.2f", a.getPercentage()), rowFont));
                    table.addCell(new Phrase(a.isPassed() ? "PASS" : "FAIL", rowFont));
                    table.addCell(new Phrase(a.getAttemptDate() != null ? new SimpleDateFormat("yyyy-MM-dd").format(a.getAttemptDate()) : "", rowFont));
                }
                document.add(table);
                document.close();
            } catch (DocumentException e) {
                throw new IOException("PDF generation failed", e);
            }
        } else {
            response.setContentType("text/csv");
            response.setHeader("Content-Disposition", "attachment; filename=\"exam_results.csv\"");
            
            try (java.io.PrintWriter writer = response.getWriter()) {
                writer.println("Attempt ID,Candidate Name,Exam Title,Score,Percentage,Result,Date");
                
                for (com.exam.model.Attempt a : attempts) {
                    User user = userDAO.getUserById(a.getUserId());
                    com.exam.model.Exam exam = examDAO.getExamById(a.getExamId());
                    
                    String userName = user != null ? user.getName() : "Unknown";
                    String examTitle = exam != null ? exam.getTitle() : "Unknown";
                    String date = a.getAttemptDate() != null ? new SimpleDateFormat("yyyy-MM-dd HH:mm").format(a.getAttemptDate()) : "";
                    
                    writer.printf("%d,\"%s\",\"%s\",%d/%.0f,%.2f%%,%s,%s\n",
                        a.getId(),
                        userName.replace("\"", "\"\""),
                        examTitle.replace("\"", "\"\""),
                        a.getScore(),
                        a.getTotalMarks(),
                        a.getPercentage(),
                        a.isPassed() ? "PASS" : "FAIL",
                        date
                    );
                }
            }
        }
    }

    private void handleRecalculateScore(HttpServletRequest request, HttpServletResponse response) 
            throws IOException {
        String attemptIdParam = request.getParameter("attemptId");
        HttpSession session = request.getSession();

        if (attemptIdParam != null) {
            try {
                int attemptId = Integer.parseInt(attemptIdParam.trim());
                Result result = attemptDAO.getResultByAttemptId(attemptId);
                
                if (result != null) {
                    com.exam.model.UserExamAttempt attempt = attemptDAO.getAttemptById(attemptId);
                    com.exam.model.Exam exam = examDAO.getExamById(attempt.getExamId());
                    List<com.exam.model.Question> questions = questionDAO.getQuestionsByExamId(exam.getId());
                    java.util.Map<Integer, Integer> userAnswers = attemptDAO.getAnswersForAttempt(attemptId);
                    
                    int score = 0;
                    int correctAnswers = 0;
                    
                    for (com.exam.model.Question q : questions) {
                        Integer selectedOption = userAnswers.get(q.getId());
                        if (selectedOption != null) {
                            com.exam.model.Option selected = questionDAO.getOptionById(selectedOption);
                            if (selected != null && selected.isCorrect()) {
                                score += q.getMarks();
                                correctAnswers++;
                            }
                        }
                    }
                    
                    int totalMarks = exam.getTotalMarks();
                    double percentage = (totalMarks > 0) ? ((double) score / totalMarks) * 100 : 0;
                    String passStatus = (percentage >= exam.getPassPercentage()) ? "PASS" : "FAIL";
                    
                    result.setTotalQuestions(questions.size());
                    result.setCorrectAnswers(correctAnswers);
                    result.setScore(score);
                    result.setPercentage(percentage);
                    result.setStatus(passStatus);
                    
                    if (attemptDAO.updateResult(result)) {
                        session.setAttribute("successMessage", "Score recalculated successfully.");
                    } else {
                        session.setAttribute("errorMessage", "Failed to update result.");
                    }
                } else {
                    session.setAttribute("errorMessage", "Result not found.");
                }
            } catch (NumberFormatException e) {
                session.setAttribute("errorMessage", "Invalid attempt ID.");
            }
        }
        response.sendRedirect(request.getContextPath() + "/admin/results");
    }
}
