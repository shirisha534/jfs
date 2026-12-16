package com.smartqueue.dao;

import com.smartqueue.model.ServiceEntity;
import com.smartqueue.util.DatabaseConnection;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;

/**
 * Data Access Object for Service Categories.
 */
public class ServiceDAO {

    /**
     * Retrieves all service categories (both active and inactive).
     */
    public List<ServiceEntity> getAllServices() {
        List<ServiceEntity> list = new ArrayList<>();
        String sql = "SELECT service_id, service_name, service_code, description, average_service_time, status, created_at FROM services ORDER BY service_id ASC";
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DatabaseConnection.getConnection();
            ps = conn.prepareStatement(sql);
            rs = ps.executeQuery();
            while (rs.next()) {
                ServiceEntity s = mapResultSet(rs);
                s.setCalculatedAvgServiceTime(getEffectiveAverageServiceTime(s.getServiceId(), s.getAverageServiceTime()));
                list.add(s);
            }
        } catch (SQLException e) {
            System.err.println("[ServiceDAO.getAllServices] Error: " + e.getMessage());
        } finally {
            DatabaseConnection.close(rs, ps, conn);
        }
        return list;
    }

    /**
     * Retrieves all ACTIVE service categories for customer token generation.
     */
    public List<ServiceEntity> getActiveServices() {
        List<ServiceEntity> list = new ArrayList<>();
        String sql = "SELECT service_id, service_name, service_code, description, average_service_time, status, created_at FROM services WHERE status = 'ACTIVE' ORDER BY service_name ASC";
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DatabaseConnection.getConnection();
            ps = conn.prepareStatement(sql);
            rs = ps.executeQuery();
            while (rs.next()) {
                ServiceEntity s = mapResultSet(rs);
                s.setCalculatedAvgServiceTime(getEffectiveAverageServiceTime(s.getServiceId(), s.getAverageServiceTime()));
                list.add(s);
            }
        } catch (SQLException e) {
            System.err.println("[ServiceDAO.getActiveServices] Error: " + e.getMessage());
        } finally {
            DatabaseConnection.close(rs, ps, conn);
        }
        return list;
    }

    /**
     * Finds a service by its primary key ID.
     */
    public ServiceEntity getServiceById(int serviceId) {
        String sql = "SELECT service_id, service_name, service_code, description, average_service_time, status, created_at FROM services WHERE service_id = ?";
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DatabaseConnection.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, serviceId);
            rs = ps.executeQuery();
            if (rs.next()) {
                ServiceEntity s = mapResultSet(rs);
                s.setCalculatedAvgServiceTime(getEffectiveAverageServiceTime(s.getServiceId(), s.getAverageServiceTime()));
                return s;
            }
        } catch (SQLException e) {
            System.err.println("[ServiceDAO.getServiceById] Error: " + e.getMessage());
        } finally {
            DatabaseConnection.close(rs, ps, conn);
        }
        return null;
    }

    /**
     * Adds a new service category.
     */
    public boolean addService(ServiceEntity service) {
        if (service == null) return false;
        String sql = "INSERT INTO services (service_name, service_code, description, average_service_time, status, created_at) VALUES (?, ?, ?, ?, ?, NOW())";
        Connection conn = null;
        PreparedStatement ps = null;

        try {
            conn = DatabaseConnection.getConnection();
            ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS);
            ps.setString(1, service.getServiceName().trim());
            ps.setString(2, service.getServiceCode().trim().toUpperCase());
            ps.setString(3, service.getDescription() != null ? service.getDescription().trim() : "");
            ps.setInt(4, service.getAverageServiceTime() > 0 ? service.getAverageServiceTime() : 10);
            ps.setString(5, service.getStatus() != null ? service.getStatus() : "ACTIVE");

            int affected = ps.executeUpdate();
            if (affected > 0) {
                try (ResultSet generatedKeys = ps.getGeneratedKeys()) {
                    if (generatedKeys.next()) {
                        service.setServiceId(generatedKeys.getInt(1));
                    }
                }
                return true;
            }
        } catch (SQLException e) {
            System.err.println("[ServiceDAO.addService] Error: " + e.getMessage());
        } finally {
            DatabaseConnection.close(ps, conn);
        }
        return false;
    }

    /**
     * Updates an existing service category.
     */
    public boolean updateService(ServiceEntity service) {
        if (service == null) return false;
        String sql = "UPDATE services SET service_name = ?, service_code = ?, description = ?, average_service_time = ?, status = ? WHERE service_id = ?";
        Connection conn = null;
        PreparedStatement ps = null;

        try {
            conn = DatabaseConnection.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setString(1, service.getServiceName().trim());
            ps.setString(2, service.getServiceCode().trim().toUpperCase());
            ps.setString(3, service.getDescription() != null ? service.getDescription().trim() : "");
            ps.setInt(4, service.getAverageServiceTime());
            ps.setString(5, service.getStatus());
            ps.setInt(6, service.getServiceId());

            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            System.err.println("[ServiceDAO.updateService] Error: " + e.getMessage());
        } finally {
            DatabaseConnection.close(ps, conn);
        }
        return false;
    }

    /**
     * Enables or disables a service category.
     */
    public boolean toggleServiceStatus(int serviceId, String status) {
        String sql = "UPDATE services SET status = ? WHERE service_id = ?";
        Connection conn = null;
        PreparedStatement ps = null;

        try {
            conn = DatabaseConnection.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setString(1, status.toUpperCase());
            ps.setInt(2, serviceId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            System.err.println("[ServiceDAO.toggleServiceStatus] Error: " + e.getMessage());
        } finally {
            DatabaseConnection.close(ps, conn);
        }
        return false;
    }

    /**
     * Computes the effective average service time in minutes.
     * Uses completed historical service records if at least 3 records exist;
     * otherwise falls back to the configured default service time.
     */
    public double getEffectiveAverageServiceTime(int serviceId, int defaultServiceTime) {
        String sql = "SELECT COUNT(*), AVG(actual_service_time) FROM service_records WHERE service_id = ?";
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DatabaseConnection.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, serviceId);
            rs = ps.executeQuery();
            if (rs.next()) {
                int count = rs.getInt(1);
                double avg = rs.getDouble(2);
                if (count >= 3 && avg > 0) {
                    return Math.round(avg * 100.0) / 100.0;
                }
            }
        } catch (SQLException e) {
            System.err.println("[ServiceDAO.getEffectiveAverageServiceTime] Error: " + e.getMessage());
        } finally {
            DatabaseConnection.close(rs, ps, conn);
        }
        return defaultServiceTime > 0 ? defaultServiceTime : 10.0;
    }

    private ServiceEntity mapResultSet(ResultSet rs) throws SQLException {
        ServiceEntity s = new ServiceEntity();
        s.setServiceId(rs.getInt("service_id"));
        s.setServiceName(rs.getString("service_name"));
        s.setServiceCode(rs.getString("service_code"));
        s.setDescription(rs.getString("description"));
        s.setAverageServiceTime(rs.getInt("average_service_time"));
        s.setStatus(rs.getString("status"));
        s.setCreatedAt(rs.getTimestamp("created_at"));
        return s;
    }
}
