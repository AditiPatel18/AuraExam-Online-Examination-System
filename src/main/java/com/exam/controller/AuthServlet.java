package com.exam.controller;

import com.exam.dao.AdminDAO;
import com.exam.dao.UserDAO;
import com.exam.model.Admin;
import com.exam.model.User;
import com.exam.util.PasswordUtil;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.util.regex.Pattern;

@WebServlet(urlPatterns = {"/auth/login", "/auth/register", "/auth/logout"})
public class AuthServlet extends HttpServlet {
    private final UserDAO userDAO = new UserDAO();
    private final AdminDAO adminDAO = new AdminDAO();

    private static final Pattern EMAIL_PATTERN = Pattern.compile("^[A-Za-z0-9+_.-]+@(.+)$");

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        String path = request.getServletPath();
        if ("/auth/logout".equals(path)) {
            handleLogout(request, response);
        } else {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        String path = request.getServletPath();
        if ("/auth/login".equals(path)) {
            handleLogin(request, response);
        } else if ("/auth/register".equals(path)) {
            handleRegister(request, response);
        } else {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
        }
    }

    private void handleLogin(HttpServletRequest request, HttpServletResponse response) 
            throws IOException {
        String emailOrUsername = request.getParameter("emailOrUsername");
        String password = request.getParameter("password");
        String role = request.getParameter("role"); // "user" or "admin"

        System.out.println("[AuthServlet] Login request reached: emailOrUsername=" + emailOrUsername + ", role=" + role);
        HttpSession session = request.getSession();

        try {
            // 1. Validation
            if (emailOrUsername == null || emailOrUsername.trim().isEmpty() ||
                password == null || password.trim().isEmpty() ||
                role == null) {
                System.out.println("[AuthServlet] Login validation failed: empty fields.");
                session.setAttribute("errorMessage", "All fields are required!");
                response.sendRedirect(request.getContextPath() + "/login.jsp");
                return;
            }

            emailOrUsername = emailOrUsername.trim();
            role = role.trim();

            if ("admin".equalsIgnoreCase(role)) {
                System.out.println("[AuthServlet] Admin lookup in progress: username=" + emailOrUsername);
                Admin admin = adminDAO.getAdminByUsername(emailOrUsername);
                if (admin == null) {
                    System.out.println("[AuthServlet] Admin not found by username, checking fallback by email.");
                    admin = adminDAO.getAdminByEmail(emailOrUsername); // fallback
                }

                System.out.println("[AuthServlet] Admin DB query completed. Found=" + (admin != null));
                if (admin != null) {
                    boolean passMatch = PasswordUtil.checkPassword(password, admin.getPassword());
                    System.out.println("[AuthServlet] Admin BCrypt password verification: match=" + passMatch);
                    if (passMatch) {
                        // Successful admin login
                        session.invalidate(); // Prevent session fixation
                        session = request.getSession(true);
                        session.setAttribute("admin", admin);
                        session.setAttribute("successMessage", "Welcome back, Administrator " + admin.getUsername() + "!");
                        String redirectTarget = request.getContextPath() + "/admin/dashboard";
                        System.out.println("[AuthServlet] Redirecting to admin dashboard: " + redirectTarget);
                        response.sendRedirect(redirectTarget);
                        return;
                    }
                }
                
                System.out.println("[AuthServlet] Admin authentication failed.");
                session.setAttribute("errorMessage", "Invalid Admin credentials!");
                response.sendRedirect(request.getContextPath() + "/login.jsp");
                
            } else {
                // User login
                System.out.println("[AuthServlet] User lookup in progress: email=" + emailOrUsername);
                User user = userDAO.getUserByEmail(emailOrUsername);
                System.out.println("[AuthServlet] User DB query completed. Found=" + (user != null));
                
                if (user != null) {
                    if ("INACTIVE".equalsIgnoreCase(user.getStatus())) {
                        System.out.println("[AuthServlet] User account is inactive: " + emailOrUsername);
                        session.setAttribute("errorMessage", "Your account is deactivated. Please contact an administrator.");
                        response.sendRedirect(request.getContextPath() + "/login.jsp");
                        return;
                    }
                    boolean passMatch = PasswordUtil.checkPassword(password, user.getPassword());
                    System.out.println("[AuthServlet] User BCrypt password verification: match=" + passMatch);
                    if (passMatch) {
                        // Successful user login
                        session.invalidate(); // Prevent session fixation
                        session = request.getSession(true);
                        session.setAttribute("user", user);
                        session.setAttribute("successMessage", "Welcome back, " + user.getName() + "!");
                        String redirectTarget = request.getContextPath() + "/user/dashboard";
                        System.out.println("[AuthServlet] Redirecting to user dashboard: " + redirectTarget);
                        response.sendRedirect(redirectTarget);
                        return;
                    }
                }
                
                System.out.println("[AuthServlet] User authentication failed.");
                session.setAttribute("errorMessage", "Invalid email or password!");
                response.sendRedirect(request.getContextPath() + "/login.jsp");
            }
        } catch (Exception e) {
            System.err.println("[AuthServlet] Exception in handleLogin: " + e.getMessage());
            e.printStackTrace();
            session.setAttribute("errorMessage", "Database or application error during login: " + e.getMessage());
            response.sendRedirect(request.getContextPath() + "/login.jsp");
        }
    }

    private void handleRegister(HttpServletRequest request, HttpServletResponse response) 
            throws IOException {
        String name = request.getParameter("name");
        String email = request.getParameter("email");
        String phone = request.getParameter("phone");
        String password = request.getParameter("password");
        String confirmPassword = request.getParameter("confirmPassword");

        System.out.println("[AuthServlet] Registration request reached: name=" + name + ", email=" + email + ", phone=" + phone);
        HttpSession session = request.getSession();

        try {
            // 1. Check for empty fields
            if (name == null || name.trim().isEmpty() ||
                email == null || email.trim().isEmpty() ||
                phone == null || phone.trim().isEmpty() ||
                password == null || password.trim().isEmpty() ||
                confirmPassword == null || confirmPassword.trim().isEmpty()) {
                System.out.println("[AuthServlet] Registration validation failed: empty fields.");
                session.setAttribute("errorMessage", "All fields are required for registration!");
                response.sendRedirect(request.getContextPath() + "/register.jsp");
                return;
            }

            name = name.trim();
            email = email.trim();
            phone = phone.trim();

            // 2. Validate email format
            if (!EMAIL_PATTERN.matcher(email).matches()) {
                System.out.println("[AuthServlet] Registration validation failed: invalid email format.");
                session.setAttribute("errorMessage", "Invalid email format!");
                response.sendRedirect(request.getContextPath() + "/register.jsp");
                return;
            }

            // 3. Validate password strength
            if (password.length() < 6) {
                System.out.println("[AuthServlet] Registration validation failed: password too short.");
                session.setAttribute("errorMessage", "Password must be at least 6 characters long!");
                response.sendRedirect(request.getContextPath() + "/register.jsp");
                return;
            }
            
            boolean hasLetter = false;
            boolean hasDigit = false;
            for (char c : password.toCharArray()) {
                if (Character.isLetter(c)) hasLetter = true;
                else if (Character.isDigit(c)) hasDigit = true;
            }
            if (!hasLetter || !hasDigit) {
                System.out.println("[AuthServlet] Registration validation failed: password missing letter/digit.");
                session.setAttribute("errorMessage", "Password must contain both letters and digits!");
                response.sendRedirect(request.getContextPath() + "/register.jsp");
                return;
            }

            // 4. Check matching passwords
            if (!password.equals(confirmPassword)) {
                System.out.println("[AuthServlet] Registration validation failed: passwords do not match.");
                session.setAttribute("errorMessage", "Passwords do not match!");
                response.sendRedirect(request.getContextPath() + "/register.jsp");
                return;
            }

            // 5. Check email uniqueness
            System.out.println("[AuthServlet] Checking email uniqueness for: " + email);
            boolean unique = userDAO.isEmailUnique(email, 0);
            System.out.println("[AuthServlet] Email unique check completed. Result=" + unique);
            if (!unique) {
                System.out.println("[AuthServlet] Email uniqueness check failed.");
                session.setAttribute("errorMessage", "Email is already registered! Please log in.");
                response.sendRedirect(request.getContextPath() + "/register.jsp");
                return;
            }

            // 6. Register user
            System.out.println("[AuthServlet] Hashing candidate password.");
            String hashedPassword = PasswordUtil.hashPassword(password);
            
            User newUser = new User();
            newUser.setName(name);
            newUser.setEmail(email);
            newUser.setPhone(phone);
            newUser.setPassword(hashedPassword);

            System.out.println("[AuthServlet] Invoking UserDAO.createUser.");
            boolean success = userDAO.createUser(newUser);
            System.out.println("[AuthServlet] UserDAO.createUser result: success=" + success);

            if (success) {
                session.setAttribute("successMessage", "Registration successful! Please log in.");
                String redirectTarget = request.getContextPath() + "/login.jsp";
                System.out.println("[AuthServlet] Redirecting to login: " + redirectTarget);
                response.sendRedirect(redirectTarget);
            } else {
                session.setAttribute("errorMessage", "Registration failed due to a database error. Please try again.");
                response.sendRedirect(request.getContextPath() + "/register.jsp");
            }
        } catch (Exception e) {
            System.err.println("[AuthServlet] Exception in handleRegister: " + e.getMessage());
            e.printStackTrace();
            session.setAttribute("errorMessage", "Database or application error during registration: " + e.getMessage());
            response.sendRedirect(request.getContextPath() + "/register.jsp");
        }
    }

    private void handleLogout(HttpServletRequest request, HttpServletResponse response) 
            throws IOException {
        HttpSession session = request.getSession(false);
        if (session != null) {
            session.invalidate();
        }
        HttpSession newSession = request.getSession(true);
        newSession.setAttribute("successMessage", "Logged out successfully!");
        response.sendRedirect(request.getContextPath() + "/login.jsp");
    }
}
