package com.smartqueue.dao;

import com.smartqueue.model.User;
import com.smartqueue.util.DatabaseConnection;
import com.smartqueue.util.PasswordUtil;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;

/**
 * Data Access Object for User entity.
 * Handles authentication, registration, customer lookups, and profile queries.
 */
public class UserDAO {

    private String lastAuthError = null;

    public String getLastAuthError() {
        return lastAuthError;
    }

    /**
     * Authenticates a user by email/username and plain-text password.
     * Supports both email (admin@smartqueue.com) and short username (admin, staff, etc.).
     * @param loginIdentifier email address or username
     * @param password raw plain-text password
     * @return User object if authentication succeeded, null otherwise
     */
    public User authenticate(String loginIdentifier, String password) {
        lastAuthError = null;
        if (loginIdentifier == null || loginIdentifier.trim().isEmpty() || password == null) {
            lastAuthError = "Email and Password are required fields.";
            return null;
        }

        String sql = "SELECT user_id, name, email, password_hash, role, phone, created_at " +
                     "FROM users " +
                     "WHERE LOWER(email) = LOWER(?) " +
                     "   OR LOWER(name) = LOWER(?) " +
                     "   OR LOWER(SUBSTRING_INDEX(email, '@', 1)) = LOWER(?) " +
                     "LIMIT 1";
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        String id = loginIdentifier.trim();
        System.out.println("[UserDAO.authenticate] Processing login attempt for: '" + id + "'");

        try {
            conn = DatabaseConnection.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setString(1, id);
            ps.setString(2, id);
            ps.setString(3, id);
            rs = ps.executeQuery();

            if (rs.next()) {
                String storedHash = rs.getString("password_hash");
                String userEmail = rs.getString("email");
                String userName = rs.getString("name");
                String userRole = rs.getString("role");

                System.out.println("[UserDAO.authenticate] Found user record: " + userName + " (" + userEmail + "), Role: " + userRole);

                if (PasswordUtil.checkPassword(password, storedHash)) {
                    System.out.println("[UserDAO.authenticate] SUCCESS: Password match verified for " + userEmail);
                    User user = new User();
                    user.setUserId(rs.getInt("user_id"));
                    user.setName(userName);
                    user.setEmail(userEmail);
                    user.setPasswordHash(storedHash);
                    user.setRole(userRole);
                    user.setPhone(rs.getString("phone"));
                    user.setCreatedAt(rs.getTimestamp("created_at"));
                    return user;
                } else {
                    System.err.println("[UserDAO.authenticate] FAILED: Password mismatch for " + userEmail);
                    lastAuthError = "Incorrect password. (Tip: Demo accounts use 'Admin@123', 'Staff@123', or 'Customer@123')";
                }
            } else {
                System.err.println("[UserDAO.authenticate] FAILED: No user found matching '" + id + "'");
                lastAuthError = "No account found matching '" + id + "'. Please check your email/username or register.";
            }
        } catch (SQLException e) {
            lastAuthError = "Database Connection Error: " + e.getMessage();
            System.err.println("[UserDAO.authenticate] SQL Error during login: " + e.getMessage());
            e.printStackTrace();
        } finally {
            DatabaseConnection.close(rs, ps, conn);
        }
        return null;
    }

    /**
     * Registers a new customer into the system.
     * Enforces unique email check and password hashing.
     */
    public boolean registerCustomer(User user) {
        if (user == null || user.getEmail() == null || user.getPasswordHash() == null) {
            return false;
        }

        if (isEmailExists(user.getEmail())) {
            return false;
        }

        String sql = "INSERT INTO users (name, email, password_hash, role, phone, created_at) VALUES (?, ?, ?, 'CUSTOMER', ?, NOW())";
        Connection conn = null;
        PreparedStatement ps = null;

        try {
            conn = DatabaseConnection.getConnection();
            ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS);
            ps.setString(1, user.getName().trim());
            ps.setString(2, user.getEmail().trim().toLowerCase());
            ps.setString(3, PasswordUtil.hashPassword(user.getPasswordHash()));
            ps.setString(4, user.getPhone() != null ? user.getPhone().trim() : "");

            int affected = ps.executeUpdate();
            if (affected > 0) {
                try (ResultSet generatedKeys = ps.getGeneratedKeys()) {
                    if (generatedKeys.next()) {
                        user.setUserId(generatedKeys.getInt(1));
                    }
                }
                user.setRole("CUSTOMER");
                return true;
            }
        } catch (SQLException e) {
            System.err.println("[UserDAO.registerCustomer] Error: " + e.getMessage());
        } finally {
            DatabaseConnection.close(ps, conn);
        }
        return false;
    }

    /**
     * Checks if an email is already registered in the system.
     */
    public boolean isEmailExists(String email) {
        if (email == null) return false;
        String sql = "SELECT COUNT(*) FROM users WHERE LOWER(email) = LOWER(?)";
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DatabaseConnection.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setString(1, email.trim());
            rs = ps.executeQuery();
            if (rs.next()) {
                return rs.getInt(1) > 0;
            }
        } catch (SQLException e) {
            System.err.println("[UserDAO.isEmailExists] Error: " + e.getMessage());
        } finally {
            DatabaseConnection.close(rs, ps, conn);
        }
        return false;
    }

    /**
     * Finds a user by ID.
     */
    public User findById(int userId) {
        String sql = "SELECT user_id, name, email, password_hash, role, phone, created_at FROM users WHERE user_id = ?";
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DatabaseConnection.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, userId);
            rs = ps.executeQuery();
            if (rs.next()) {
                User u = new User();
                u.setUserId(rs.getInt("user_id"));
                u.setName(rs.getString("name"));
                u.setEmail(rs.getString("email"));
                u.setPasswordHash(rs.getString("password_hash"));
                u.setRole(rs.getString("role"));
                u.setPhone(rs.getString("phone"));
                u.setCreatedAt(rs.getTimestamp("created_at"));
                return u;
            }
        } catch (SQLException e) {
            System.err.println("[UserDAO.findById] Error: " + e.getMessage());
        } finally {
            DatabaseConnection.close(rs, ps, conn);
        }
        return null;
    }

    /**
     * Finds a user by email.
     */
    public User findByEmail(String email) {
        if (email == null) return null;
        String sql = "SELECT user_id, name, email, password_hash, role, phone, created_at FROM users WHERE LOWER(email) = LOWER(?)";
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DatabaseConnection.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setString(1, email.trim());
            rs = ps.executeQuery();
            if (rs.next()) {
                User u = new User();
                u.setUserId(rs.getInt("user_id"));
                u.setName(rs.getString("name"));
                u.setEmail(rs.getString("email"));
                u.setPasswordHash(rs.getString("password_hash"));
                u.setRole(rs.getString("role"));
                u.setPhone(rs.getString("phone"));
                u.setCreatedAt(rs.getTimestamp("created_at"));
                return u;
            }
        } catch (SQLException e) {
            System.err.println("[UserDAO.findByEmail] Error: " + e.getMessage());
        } finally {
            DatabaseConnection.close(rs, ps, conn);
        }
        return null;
    }

    /**
     * Returns a list of all registered customers.
     */
    public List<User> getAllCustomers() {
        List<User> list = new ArrayList<>();
        String sql = "SELECT user_id, name, email, role, phone, created_at FROM users WHERE role = 'CUSTOMER' ORDER BY created_at DESC";
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DatabaseConnection.getConnection();
            ps = conn.prepareStatement(sql);
            rs = ps.executeQuery();
            while (rs.next()) {
                User u = new User();
                u.setUserId(rs.getInt("user_id"));
                u.setName(rs.getString("name"));
                u.setEmail(rs.getString("email"));
                u.setRole(rs.getString("role"));
                u.setPhone(rs.getString("phone"));
                u.setCreatedAt(rs.getTimestamp("created_at"));
                list.add(u);
            }
        } catch (SQLException e) {
            System.err.println("[UserDAO.getAllCustomers] Error: " + e.getMessage());
        } finally {
            DatabaseConnection.close(rs, ps, conn);
        }
        return list;
    }

    /**
     * Searches customers by name, email, or phone.
     */
    public List<User> searchCustomers(String query) {
        List<User> list = new ArrayList<>();
        if (query == null || query.trim().isEmpty()) {
            return getAllCustomers();
        }

        String sql = "SELECT user_id, name, email, role, phone, created_at FROM users " +
                     "WHERE role = 'CUSTOMER' AND (LOWER(name) LIKE ? OR LOWER(email) LIKE ? OR phone LIKE ?) " +
                     "ORDER BY created_at DESC";
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DatabaseConnection.getConnection();
            ps = conn.prepareStatement(sql);
            String pattern = "%" + query.trim().toLowerCase() + "%";
            ps.setString(1, pattern);
            ps.setString(2, pattern);
            ps.setString(3, pattern);
            rs = ps.executeQuery();
            while (rs.next()) {
                User u = new User();
                u.setUserId(rs.getInt("user_id"));
                u.setName(rs.getString("name"));
                u.setEmail(rs.getString("email"));
                u.setRole(rs.getString("role"));
                u.setPhone(rs.getString("phone"));
                u.setCreatedAt(rs.getTimestamp("created_at"));
                list.add(u);
            }
        } catch (SQLException e) {
            System.err.println("[UserDAO.searchCustomers] Error: " + e.getMessage());
        } finally {
            DatabaseConnection.close(rs, ps, conn);
        }
        return list;
    }

    /**
     * Counts the total number of registered customers.
     */
    public int countTotalCustomers() {
        String sql = "SELECT COUNT(*) FROM users WHERE role = 'CUSTOMER'";
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DatabaseConnection.getConnection();
            ps = conn.prepareStatement(sql);
            rs = ps.executeQuery();
            if (rs.next()) {
                return rs.getInt(1);
            }
        } catch (SQLException e) {
            System.err.println("[UserDAO.countTotalCustomers] Error: " + e.getMessage());
        } finally {
            DatabaseConnection.close(rs, ps, conn);
        }
        return 0;
    }
}
