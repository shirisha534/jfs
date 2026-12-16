package com.smartqueue.util;

import java.io.InputStream;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;
import java.util.Properties;

/**
 * Database Connection Manager for Smart Queue System.
 * Reads configuration from db.properties in classpath with robust fallbacks and diagnostics.
 */
public class DatabaseConnection {

    private static String url;
    private static String user;
    private static String password;
    private static String driver;
    private static String lastError = null;

    static {
        loadProperties();
    }

    private static synchronized void loadProperties() {
        Properties props = new Properties();
        InputStream in = null;
        try {
            // Try standard class loader
            in = DatabaseConnection.class.getClassLoader().getResourceAsStream("db.properties");
            if (in == null) {
                // Try context class loader (Tomcat webapp)
                in = Thread.currentThread().getContextClassLoader().getResourceAsStream("db.properties");
            }
            if (in == null) {
                in = DatabaseConnection.class.getResourceAsStream("/db.properties");
            }

            if (in != null) {
                props.load(in);
                driver = props.getProperty("db.driver", "com.mysql.cj.jdbc.Driver").trim();
                url = props.getProperty("db.url", "jdbc:mysql://127.0.0.1:3306/smart_queue_db?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC").trim();
                user = props.getProperty("db.user", "root").trim();
                password = props.getProperty("db.password", "siri yadav").trim();
                System.out.println("[DatabaseConnection] Loaded db.properties -> URL: " + url + ", User: " + user);
            } else {
                // Fallback default properties using 127.0.0.1 for maximum reliability on Windows
                driver = "com.mysql.cj.jdbc.Driver";
                url = "jdbc:mysql://127.0.0.1:3306/smart_queue_db?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC&characterEncoding=UTF-8";
                user = "root";
                password = "siri yadav";
                System.out.println("[DatabaseConnection] Using default configuration -> URL: " + url + ", User: " + user);
            }
        } catch (Exception e) {
            lastError = e.getMessage();
            System.err.println("[DatabaseConnection] Warning: Could not read db.properties: " + e.getMessage());
            driver = "com.mysql.cj.jdbc.Driver";
            url = "jdbc:mysql://127.0.0.1:3306/smart_queue_db?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC&characterEncoding=UTF-8";
            user = "root";
            password = "siri yadav";
        } finally {
            if (in != null) {
                try { in.close(); } catch (Exception ignored) {}
            }
        }

        try {
            Class.forName(driver);
        } catch (ClassNotFoundException e) {
            try {
                Class.forName("com.mysql.jdbc.Driver");
            } catch (ClassNotFoundException ex) {
                lastError = "MySQL JDBC Driver not found on classpath: " + ex.getMessage();
                System.err.println("[DatabaseConnection] CRITICAL: MySQL Driver not found on classpath!");
            }
        }
    }

    /**
     * Obtains a new active connection to the MySQL database.
     * @return Connection object
     * @throws SQLException if a database access error occurs
     */
    public static Connection getConnection() throws SQLException {
        if (url == null || driver == null) {
            loadProperties();
        }
        try {
            Connection conn = DriverManager.getConnection(url, user, password);
            lastError = null;
            return conn;
        } catch (SQLException e) {
            lastError = e.getMessage();
            System.err.println("[DatabaseConnection] Failed to connect to MySQL [" + url + "]: " + e.getMessage());
            throw e;
        }
    }

    /**
     * Safely closes one or more database resources (Connection, Statement, ResultSet).
     * @param closeables resources to close
     */
    public static void close(AutoCloseable... closeables) {
        if (closeables != null) {
            for (AutoCloseable c : closeables) {
                if (c != null) {
                    try {
                        c.close();
                    } catch (Exception ignored) {
                    }
                }
            }
        }
    }

    /**
     * Returns the last recorded connection error, or null if healthy.
     */
    public static String getLastError() {
        return lastError;
    }

    /**
     * Diagnostic helper to test the database connection.
     * @return true if connection succeeds, false otherwise
     */
    public static boolean testConnection() {
        try (Connection conn = getConnection()) {
            boolean valid = conn != null && !conn.isClosed();
            if (valid) {
                lastError = null;
            }
            return valid;
        } catch (Exception e) {
            lastError = e.getMessage();
            System.err.println("[DatabaseConnection] Test connection failed: " + e.getMessage());
            return false;
        }
    }

    public static String getStatusMessage() {
        if (testConnection()) {
            return "Connected to MySQL (smart_queue_db)";
        } else {
            return "Connection Failed: " + (lastError != null ? lastError : "Unknown error");
        }
    }

    public static void main(String[] args) {
        System.out.println("Testing MySQL Connection...");
        boolean connected = testConnection();
        if (connected) {
            System.out.println("SUCCESS: Connected to MySQL database successfully!");
        } else {
            System.out.println("NOTICE: Could not connect: " + lastError);
        }
    }
}
