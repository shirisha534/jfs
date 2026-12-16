package com.smartqueue.servlet;

import com.smartqueue.dao.UserDAO;
import com.smartqueue.model.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;

/**
 * Handles user login and role-based session establishment.
 */
@WebServlet(name = "AuthenticationServlet", urlPatterns = {"/login"})
public class AuthenticationServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private final UserDAO userDAO = new UserDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session != null && session.getAttribute("currentUser") != null) {
            User user = (User) session.getAttribute("currentUser");
            if (user.isAdminOrStaff()) {
                response.sendRedirect(request.getContextPath() + "/admin/dashboard");
            } else {
                response.sendRedirect(request.getContextPath() + "/customer/dashboard");
            }
            return;
        }

        // Check and report DB status on login page
        boolean isDbConnected = com.smartqueue.util.DatabaseConnection.testConnection();
        request.setAttribute("dbConnected", isDbConnected);
        if (!isDbConnected) {
            request.setAttribute("dbErrorMessage", com.smartqueue.util.DatabaseConnection.getLastError());
        }

        // Show login view
        request.getRequestDispatcher("/WEB-INF/views/auth/login.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String email = request.getParameter("email");
        String password = request.getParameter("password");

        // Basic client input validation
        if (email == null || email.trim().isEmpty() || password == null || password.trim().isEmpty()) {
            request.setAttribute("errorMessage", "Email / Username and Password are required fields.");
            request.setAttribute("enteredEmail", email);
            request.setAttribute("dbConnected", com.smartqueue.util.DatabaseConnection.testConnection());
            request.getRequestDispatcher("/WEB-INF/views/auth/login.jsp").forward(request, response);
            return;
        }

        User user = userDAO.authenticate(email.trim(), password);

        if (user != null) {
            // Establish session
            HttpSession oldSession = request.getSession(false);
            if (oldSession != null) {
                oldSession.invalidate();
            }
            HttpSession newSession = request.getSession(true);
            newSession.setAttribute("currentUser", user);

            System.out.println("[AuthenticationServlet] Logged in successfully: " + user.getEmail() + " as " + user.getRole());

            // Redirect according to user role
            if (user.isAdminOrStaff()) {
                response.sendRedirect(request.getContextPath() + "/admin/dashboard");
            } else {
                response.sendRedirect(request.getContextPath() + "/customer/dashboard");
            }
        } else {
            String error = userDAO.getLastAuthError();
            if (error == null || error.isEmpty()) {
                error = "Invalid credentials. Please verify your email/username and password.";
            }
            System.err.println("[AuthenticationServlet] Login rejected: " + error);
            request.setAttribute("errorMessage", error);
            request.setAttribute("enteredEmail", email);
            request.setAttribute("dbConnected", com.smartqueue.util.DatabaseConnection.testConnection());
            request.getRequestDispatcher("/WEB-INF/views/auth/login.jsp").forward(request, response);
        }
    }
}
