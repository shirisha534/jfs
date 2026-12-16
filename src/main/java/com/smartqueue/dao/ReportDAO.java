package com.smartqueue.dao;

import com.smartqueue.model.DailyReport;
import com.smartqueue.model.DashboardStats;
import com.smartqueue.model.ServiceRecord;
import com.smartqueue.util.DatabaseConnection;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

/**
 * Data Access Object for analytical queries, reports, and administrative dashboard statistics.
 */
public class ReportDAO {

    private final UserDAO userDAO = new UserDAO();

    /**
     * Aggregates live system-wide statistics for the Admin/Staff dashboard.
     */
    public DashboardStats getAdminDashboardStats() {
        DashboardStats stats = new DashboardStats();
        stats.setTotalRegisteredCustomers(userDAO.countTotalCustomers());

        String sql = "SELECT " +
                     "COUNT(*) AS total_today, " +
                     "SUM(CASE WHEN status = 'WAITING' THEN 1 ELSE 0 END) AS waiting_today, " +
                     "SUM(CASE WHEN status = 'SERVING' THEN 1 ELSE 0 END) AS serving_today, " +
                     "SUM(CASE WHEN status = 'COMPLETED' THEN 1 ELSE 0 END) AS completed_today, " +
                     "SUM(CASE WHEN status = 'CANCELLED' THEN 1 ELSE 0 END) AS cancelled_today " +
                     "FROM tokens WHERE token_date = CURRENT_DATE()";

        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DatabaseConnection.getConnection();
            ps = conn.prepareStatement(sql);
            rs = ps.executeQuery();
            if (rs.next()) {
                stats.setTotalTokensToday(rs.getInt("total_today"));
                stats.setWaitingCustomersToday(rs.getInt("waiting_today"));
                stats.setCurrentlyServingToday(rs.getInt("serving_today"));
                stats.setCompletedTokensToday(rs.getInt("completed_today"));
                stats.setCancelledTokensToday(rs.getInt("cancelled_today"));
            }

            // Average service duration from completed service records
            String avgServiceSql = "SELECT AVG(actual_service_time) FROM service_records";
            try (PreparedStatement psAvg = conn.prepareStatement(avgServiceSql);
                 ResultSet rsAvg = psAvg.executeQuery()) {
                if (rsAvg.next()) {
                    double avg = rsAvg.getDouble(1);
                    stats.setAverageServiceTimeMinutes(Math.round(avg * 10.0) / 10.0);
                }
            }

            // Average wait time (created_at to start_time for completed or serving tokens today)
            String avgWaitSql = "SELECT AVG(TIMESTAMPDIFF(MINUTE, created_at, start_time)) FROM tokens " +
                                "WHERE token_date = CURRENT_DATE() AND start_time IS NOT NULL";
            try (PreparedStatement psWait = conn.prepareStatement(avgWaitSql);
                 ResultSet rsWait = psWait.executeQuery()) {
                if (rsWait.next()) {
                    double avgWait = rsWait.getDouble(1);
                    stats.setAverageWaitTimeMinutes(Math.round(avgWait * 10.0) / 10.0);
                }
            }

        } catch (SQLException e) {
            System.err.println("[ReportDAO.getAdminDashboardStats] Error: " + e.getMessage());
        } finally {
            DatabaseConnection.close(rs, ps, conn);
        }

        return stats;
    }

    /**
     * Generates a date-filtered analytical report aggregated by service and date.
     */
    public List<DailyReport> getDailyReports(String startDate, String endDate, Integer serviceId) {
        List<DailyReport> list = new ArrayList<>();
        StringBuilder sb = new StringBuilder();
        sb.append("SELECT t.token_date, s.service_name, ")
          .append("COUNT(t.token_id) AS total_tokens, ")
          .append("SUM(CASE WHEN t.status = 'COMPLETED' THEN 1 ELSE 0 END) AS completed_tokens, ")
          .append("SUM(CASE WHEN t.status = 'CANCELLED' THEN 1 ELSE 0 END) AS cancelled_tokens, ")
          .append("AVG(CASE WHEN t.start_time IS NOT NULL THEN TIMESTAMPDIFF(MINUTE, t.created_at, t.start_time) ELSE NULL END) AS avg_wait_time, ")
          .append("AVG(sr.actual_service_time) AS avg_service_duration ")
          .append("FROM tokens t ")
          .append("JOIN services s ON t.service_id = s.service_id ")
          .append("LEFT JOIN service_records sr ON t.token_id = sr.token_id ")
          .append("WHERE 1=1 ");

        if (startDate != null && !startDate.trim().isEmpty()) {
            sb.append("AND t.token_date >= ? ");
        }
        if (endDate != null && !endDate.trim().isEmpty()) {
            sb.append("AND t.token_date <= ? ");
        }
        if (serviceId != null && serviceId > 0) {
            sb.append("AND t.service_id = ? ");
        }

        sb.append("GROUP BY t.token_date, s.service_name ")
          .append("ORDER BY t.token_date DESC, s.service_name ASC");

        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DatabaseConnection.getConnection();
            ps = conn.prepareStatement(sb.toString());
            int idx = 1;
            if (startDate != null && !startDate.trim().isEmpty()) {
                ps.setString(idx++, startDate.trim());
            }
            if (endDate != null && !endDate.trim().isEmpty()) {
                ps.setString(idx++, endDate.trim());
            }
            if (serviceId != null && serviceId > 0) {
                ps.setInt(idx++, serviceId);
            }

            rs = ps.executeQuery();
            while (rs.next()) {
                DailyReport r = new DailyReport();
                r.setDate(rs.getString("token_date"));
                r.setServiceName(rs.getString("service_name"));
                r.setTotalTokens(rs.getInt("total_tokens"));
                r.setCompletedTokens(rs.getInt("completed_tokens"));
                r.setCancelledTokens(rs.getInt("cancelled_tokens"));
                r.setAvgWaitTime(Math.round(rs.getDouble("avg_wait_time") * 10.0) / 10.0);
                r.setAvgServiceDuration(Math.round(rs.getDouble("avg_service_duration") * 10.0) / 10.0);
                list.add(r);
            }
        } catch (SQLException e) {
            System.err.println("[ReportDAO.getDailyReports] Error: " + e.getMessage());
        } finally {
            DatabaseConnection.close(rs, ps, conn);
        }

        return list;
    }

    /**
     * Retrieves recent completed service records for quick audit and verification.
     */
    public List<ServiceRecord> getRecentServiceRecords(int limit) {
        List<ServiceRecord> list = new ArrayList<>();
        String sql = "SELECT sr.record_id, sr.token_id, sr.service_id, sr.actual_service_time, sr.completion_date, " +
                     "t.token_number, s.service_name, u.name AS customer_name " +
                     "FROM service_records sr " +
                     "JOIN tokens t ON sr.token_id = t.token_id " +
                     "JOIN services s ON sr.service_id = s.service_id " +
                     "JOIN users u ON t.user_id = u.user_id " +
                     "ORDER BY sr.completion_date DESC LIMIT ?";

        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DatabaseConnection.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, limit > 0 ? limit : 10);
            rs = ps.executeQuery();
            while (rs.next()) {
                ServiceRecord r = new ServiceRecord();
                r.setRecordId(rs.getInt("record_id"));
                r.setTokenId(rs.getInt("token_id"));
                r.setServiceId(rs.getInt("service_id"));
                r.setActualServiceTime(rs.getDouble("actual_service_time"));
                r.setCompletionDate(rs.getTimestamp("completion_date"));
                r.setTokenNumber(rs.getString("token_number"));
                r.setServiceName(rs.getString("service_name"));
                r.setCustomerName(rs.getString("customer_name"));
                list.add(r);
            }
        } catch (SQLException e) {
            System.err.println("[ReportDAO.getRecentServiceRecords] Error: " + e.getMessage());
        } finally {
            DatabaseConnection.close(rs, ps, conn);
        }

        return list;
    }
}
