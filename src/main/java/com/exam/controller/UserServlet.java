package com.exam.controller;

import com.exam.dao.AttemptDAO;
import com.exam.dao.ExamDAO;
import com.exam.dao.UserDAO;
import com.exam.model.Exam;
import com.exam.model.Result;
import com.exam.model.User;
import com.exam.util.PasswordUtil;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.util.List;

@WebServlet(urlPatterns = {"/user/dashboard", "/user/profile", "/user/profile/update", "/user/profile/password"})
public class UserServlet extends HttpServlet {
    private final UserDAO userDAO = new UserDAO();
    private final ExamDAO examDAO = new ExamDAO();
    private final AttemptDAO attemptDAO = new AttemptDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        String path = request.getServletPath();
        
        if ("/user/dashboard".equals(path)) {
            renderDashboard(request, response);
        } else if ("/user/profile".equals(path)) {
            renderProfile(request, response);
        } else {
            response.sendRedirect(request.getContextPath() + "/user/dashboard");
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        String path = request.getServletPath();
        
        if ("/user/profile/update".equals(path)) {
            handleProfileUpdate(request, response);
        } else if ("/user/profile/password".equals(path)) {
            handlePasswordUpdate(request, response);
        } else {
            response.sendRedirect(request.getContextPath() + "/user/dashboard");
        }
    }

    private void renderDashboard(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        HttpSession session = request.getSession();
        User currentUser = (User) session.getAttribute("user");
        
        // Load fresh details for the user just in case
        User freshUser = userDAO.getUserById(currentUser.getId());
        session.setAttribute("user", freshUser);

        // Update exam statuses
        examDAO.updateExamStatuses();

        // Fetch filtered exams
        List<Exam> activeExams = examDAO.getActiveExams();
        List<Exam> upcomingExams = examDAO.getUpcomingExams();
        request.setAttribute("exams", activeExams); // Using "exams" for backward compatibility in the JSP loop
        request.setAttribute("upcomingExams", upcomingExams);

        // Fetch candidate's past results
        List<Result> results = attemptDAO.getResultsByUserId(freshUser.getId());
        request.setAttribute("results", results);

        // Fetch leaderboard
        List<Result> leaderboard = attemptDAO.getLeaderboard(5);
        request.setAttribute("leaderboard", leaderboard);

        request.getRequestDispatcher("/WEB-INF/views/user/dashboard.jsp").forward(request, response);
    }

    private void renderProfile(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        HttpSession session = request.getSession();
        User currentUser = (User) session.getAttribute("user");
        
        // Force database refresh
        User freshUser = userDAO.getUserById(currentUser.getId());
        session.setAttribute("user", freshUser);

        request.getRequestDispatcher("/WEB-INF/views/user/profile.jsp").forward(request, response);
    }

    private void handleProfileUpdate(HttpServletRequest request, HttpServletResponse response) 
            throws IOException {
        String name = request.getParameter("name");
        String email = request.getParameter("email");
        String phone = request.getParameter("phone");

        HttpSession session = request.getSession();
        User currentUser = (User) session.getAttribute("user");

        if (name == null || name.trim().isEmpty() ||
            email == null || email.trim().isEmpty() ||
            phone == null || phone.trim().isEmpty()) {
            session.setAttribute("errorMessage", "All profile fields are required!");
            response.sendRedirect(request.getContextPath() + "/user/profile");
            return;
        }

        name = name.trim();
        email = email.trim();
        phone = phone.trim();

        // Check email uniqueness, excluding this user's current record
        if (!userDAO.isEmailUnique(email, currentUser.getId())) {
            session.setAttribute("errorMessage", "Email is already in use by another user!");
            response.sendRedirect(request.getContextPath() + "/user/profile");
            return;
        }

        currentUser.setName(name);
        currentUser.setEmail(email);
        currentUser.setPhone(phone);

        if (userDAO.updateUser(currentUser)) {
            session.setAttribute("user", currentUser); // update session
            session.setAttribute("successMessage", "Profile updated successfully!");
        } else {
            session.setAttribute("errorMessage", "Failed to update profile. Try again later.");
        }
        response.sendRedirect(request.getContextPath() + "/user/profile");
    }

    private void handlePasswordUpdate(HttpServletRequest request, HttpServletResponse response) 
            throws IOException {
        String oldPassword = request.getParameter("oldPassword");
        String newPassword = request.getParameter("newPassword");
        String confirmNewPassword = request.getParameter("confirmNewPassword");

        HttpSession session = request.getSession();
        User currentUser = (User) session.getAttribute("user");

        if (oldPassword == null || oldPassword.isEmpty() ||
            newPassword == null || newPassword.isEmpty() ||
            confirmNewPassword == null || confirmNewPassword.isEmpty()) {
            session.setAttribute("errorMessage", "All password fields are required!");
            response.sendRedirect(request.getContextPath() + "/user/profile");
            return;
        }

        // Fetch current user details from DB to make sure we have the latest hashed password
        User dbUser = userDAO.getUserById(currentUser.getId());

        // 1. Verify old password
        if (!PasswordUtil.checkPassword(oldPassword, dbUser.getPassword())) {
            session.setAttribute("errorMessage", "Incorrect current password!");
            response.sendRedirect(request.getContextPath() + "/user/profile");
            return;
        }

        // 2. Validate new password strength
        if (newPassword.length() < 6) {
            session.setAttribute("errorMessage", "New password must be at least 6 characters long!");
            response.sendRedirect(request.getContextPath() + "/user/profile");
            return;
        }

        boolean hasLetter = false;
        boolean hasDigit = false;
        for (char c : newPassword.toCharArray()) {
            if (Character.isLetter(c)) hasLetter = true;
            else if (Character.isDigit(c)) hasDigit = true;
        }
        if (!hasLetter || !hasDigit) {
            session.setAttribute("errorMessage", "New password must contain both letters and digits!");
            response.sendRedirect(request.getContextPath() + "/user/profile");
            return;
        }

        // 3. Check matching
        if (!newPassword.equals(confirmNewPassword)) {
            session.setAttribute("errorMessage", "New passwords do not match!");
            response.sendRedirect(request.getContextPath() + "/user/profile");
            return;
        }

        // 4. Update password
        String newHashed = PasswordUtil.hashPassword(newPassword);
        if (userDAO.updatePassword(currentUser.getId(), newHashed)) {
            session.setAttribute("successMessage", "Password updated successfully!");
        } else {
            session.setAttribute("errorMessage", "Failed to update password due to a database error.");
        }
        response.sendRedirect(request.getContextPath() + "/user/profile");
    }
}
