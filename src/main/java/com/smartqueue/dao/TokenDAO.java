package com.smartqueue.dao;

import com.smartqueue.model.ServiceEntity;
import com.smartqueue.model.Token;
import com.smartqueue.util.DatabaseConnection;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.List;

/**
 * Data Access Object for Token operations.
 * Implements strict FIFO queue processing, wait-time estimation algorithms,
 * and concurrency-safe transactional queue state transitions.
 */
public class TokenDAO {

    private final ServiceDAO serviceDAO = new ServiceDAO();

    /**
     * Checks if a customer already has an active (WAITING or SERVING) token for a service.
     */
    public boolean hasActiveToken(int userId, int serviceId) {
        String sql = "SELECT COUNT(*) FROM tokens WHERE user_id = ? AND service_id = ? AND status IN ('WAITING', 'SERVING') AND token_date = CURRENT_DATE()";
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DatabaseConnection.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, userId);
            ps.setInt(2, serviceId);
            rs = ps.executeQuery();
            if (rs.next()) {
                return rs.getInt(1) > 0;
            }
        } catch (SQLException e) {
            System.err.println("[TokenDAO.hasActiveToken] Error: " + e.getMessage());
        } finally {
            DatabaseConnection.close(rs, ps, conn);
        }
        return false;
    }

    /**
     * Generates a new unique token for a customer.
     * Enforces duplicate active token prevention and generates formatted token numbers.
     */
    public synchronized Token generateToken(int userId, int serviceId, String notes) throws SQLException {
        if (hasActiveToken(userId, serviceId)) {
            throw new IllegalStateException("You already have an active token for this service today. Please wait until your turn is completed.");
        }

        ServiceEntity service = serviceDAO.getServiceById(serviceId);
        if (service == null || !service.isActive()) {
            throw new IllegalArgumentException("Selected service is invalid or currently inactive.");
        }

        Connection conn = null;
        PreparedStatement psSeq = null;
        PreparedStatement psInsert = null;
        ResultSet rsSeq = null;

        try {
            conn = DatabaseConnection.getConnection();
            conn.setAutoCommit(false);

            // Calculate daily sequence number for this service
            String seqSql = "SELECT COUNT(*) FROM tokens WHERE service_id = ? AND token_date = CURRENT_DATE() FOR UPDATE";
            psSeq = conn.prepareStatement(seqSql);
            psSeq.setInt(1, serviceId);
            rsSeq = psSeq.executeQuery();
            int sequence = 101;
            if (rsSeq.next()) {
                sequence += rsSeq.getInt(1);
            }

            String tokenNumber = String.format("%s-%03d", service.getServiceCode().toUpperCase(), sequence);

            String insertSql = "INSERT INTO tokens (token_number, user_id, service_id, token_date, created_at, status, notes) " +
                               "VALUES (?, ?, ?, CURRENT_DATE(), NOW(), 'WAITING', ?)";
            psInsert = conn.prepareStatement(insertSql, Statement.RETURN_GENERATED_KEYS);
            psInsert.setString(1, tokenNumber);
            psInsert.setInt(2, userId);
            psInsert.setInt(3, serviceId);
            psInsert.setString(4, notes != null ? notes.trim() : "");

            int affected = psInsert.executeUpdate();
            if (affected == 0) {
                conn.rollback();
                throw new SQLException("Failed to create token record in database.");
            }

            int tokenId = 0;
            try (ResultSet gk = psInsert.getGeneratedKeys()) {
                if (gk.next()) {
                    tokenId = gk.getInt(1);
                }
            }

            conn.commit();

            // Retrieve populated token with queue metrics
            return getTokenById(tokenId);
        } catch (SQLException e) {
            if (conn != null) {
                try { conn.rollback(); } catch (SQLException ignored) {}
            }
            throw e;
        } finally {
            DatabaseConnection.close(rsSeq, psSeq, psInsert, conn);
        }
    }

    /**
     * Gets a token by its primary key with full queue calculations and joined user/service details.
     */
    public Token getTokenById(int tokenId) {
        String sql = "SELECT t.token_id, t.token_number, t.user_id, t.service_id, t.token_date, " +
                     "t.created_at, t.start_time, t.completed_at, t.status, t.notes, " +
                     "u.name AS user_name, u.email AS user_email, u.phone AS user_phone, " +
                     "s.service_name, s.service_code, s.average_service_time " +
                     "FROM tokens t " +
                     "JOIN users u ON t.user_id = u.user_id " +
                     "JOIN services s ON t.service_id = s.service_id " +
                     "WHERE t.token_id = ?";

        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DatabaseConnection.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, tokenId);
            rs = ps.executeQuery();
            if (rs.next()) {
                Token token = mapResultSet(rs);
                populateQueueMetrics(token);
                return token;
            }
        } catch (SQLException e) {
            System.err.println("[TokenDAO.getTokenById] Error: " + e.getMessage());
        } finally {
            DatabaseConnection.close(rs, ps, conn);
        }
        return null;
    }

    /**
     * Gets the customer's most recent active token (WAITING or SERVING).
     */
    public Token getActiveTokenForUser(int userId) {
        String sql = "SELECT t.token_id, t.token_number, t.user_id, t.service_id, t.token_date, " +
                     "t.created_at, t.start_time, t.completed_at, t.status, t.notes, " +
                     "u.name AS user_name, u.email AS user_email, u.phone AS user_phone, " +
                     "s.service_name, s.service_code, s.average_service_time " +
                     "FROM tokens t " +
                     "JOIN users u ON t.user_id = u.user_id " +
                     "JOIN services s ON t.service_id = s.service_id " +
                     "WHERE t.user_id = ? AND t.status IN ('WAITING', 'SERVING') AND t.token_date = CURRENT_DATE() " +
                     "ORDER BY FIELD(t.status, 'SERVING', 'WAITING'), t.created_at ASC LIMIT 1";

        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DatabaseConnection.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, userId);
            rs = ps.executeQuery();
            if (rs.next()) {
                Token token = mapResultSet(rs);
                populateQueueMetrics(token);
                return token;
            }
        } catch (SQLException e) {
            System.err.println("[TokenDAO.getActiveTokenForUser] Error: " + e.getMessage());
        } finally {
            DatabaseConnection.close(rs, ps, conn);
        }
        return null;
    }

    /**
     * Gets all tokens generated by a customer (active and historical).
     */
    public List<Token> getAllTokensByUser(int userId) {
        List<Token> list = new ArrayList<>();
        String sql = "SELECT t.token_id, t.token_number, t.user_id, t.service_id, t.token_date, " +
                     "t.created_at, t.start_time, t.completed_at, t.status, t.notes, " +
                     "u.name AS user_name, u.email AS user_email, u.phone AS user_phone, " +
                     "s.service_name, s.service_code, s.average_service_time " +
                     "FROM tokens t " +
                     "JOIN users u ON t.user_id = u.user_id " +
                     "JOIN services s ON t.service_id = s.service_id " +
                     "WHERE t.user_id = ? " +
                     "ORDER BY t.created_at DESC";

        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DatabaseConnection.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, userId);
            rs = ps.executeQuery();
            while (rs.next()) {
                Token token = mapResultSet(rs);
                if (token.isActive()) {
                    populateQueueMetrics(token);
                }
                list.add(token);
            }
        } catch (SQLException e) {
            System.err.println("[TokenDAO.getAllTokensByUser] Error: " + e.getMessage());
        } finally {
            DatabaseConnection.close(rs, ps, conn);
        }
        return list;
    }

    /**
     * Gets the token currently in SERVING status for a specific service today.
     */
    public Token getCurrentlyServingToken(int serviceId) {
        String sql = "SELECT t.token_id, t.token_number, t.user_id, t.service_id, t.token_date, " +
                     "t.created_at, t.start_time, t.completed_at, t.status, t.notes, " +
                     "u.name AS user_name, u.email AS user_email, u.phone AS user_phone, " +
                     "s.service_name, s.service_code, s.average_service_time " +
                     "FROM tokens t " +
                     "JOIN users u ON t.user_id = u.user_id " +
                     "JOIN services s ON t.service_id = s.service_id " +
                     "WHERE t.service_id = ? AND t.status = 'SERVING' AND t.token_date = CURRENT_DATE() " +
                     "LIMIT 1";

        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DatabaseConnection.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, serviceId);
            rs = ps.executeQuery();
            if (rs.next()) {
                Token token = mapResultSet(rs);
                token.setQueuePosition(0);
                token.setCustomersAhead(0);
                token.setEstimatedWaitTimeMinutes(0);
                return token;
            }
        } catch (SQLException e) {
            System.err.println("[TokenDAO.getCurrentlyServingToken] Error: " + e.getMessage());
        } finally {
            DatabaseConnection.close(rs, ps, conn);
        }
        return null;
    }

    /**
     * Retrieves the active queue (WAITING and SERVING tokens) in FIFO order.
     */
    public List<Token> getActiveQueue(Integer serviceId) {
        List<Token> list = new ArrayList<>();
        StringBuilder sb = new StringBuilder();
        sb.append("SELECT t.token_id, t.token_number, t.user_id, t.service_id, t.token_date, ")
          .append("t.created_at, t.start_time, t.completed_at, t.status, t.notes, ")
          .append("u.name AS user_name, u.email AS user_email, u.phone AS user_phone, ")
          .append("s.service_name, s.service_code, s.average_service_time ")
          .append("FROM tokens t ")
          .append("JOIN users u ON t.user_id = u.user_id ")
          .append("JOIN services s ON t.service_id = s.service_id ")
          .append("WHERE t.status IN ('WAITING', 'SERVING') AND t.token_date = CURRENT_DATE() ");

        if (serviceId != null && serviceId > 0) {
            sb.append("AND t.service_id = ? ");
        }

        // FIFO order: SERVING first, then earliest WAITING by created_at, then token_id
        sb.append("ORDER BY FIELD(t.status, 'SERVING', 'WAITING'), t.created_at ASC, t.token_id ASC");

        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DatabaseConnection.getConnection();
            ps = conn.prepareStatement(sb.toString());
            if (serviceId != null && serviceId > 0) {
                ps.setInt(1, serviceId);
            }
            rs = ps.executeQuery();
            while (rs.next()) {
                Token t = mapResultSet(rs);
                populateQueueMetrics(t);
                list.add(t);
            }
        } catch (SQLException e) {
            System.err.println("[TokenDAO.getActiveQueue] Error: " + e.getMessage());
        } finally {
            DatabaseConnection.close(rs, ps, conn);
        }
        return list;
    }

    /**
     * Retrieves all tokens generated today with optional service and status filters.
     */
    public List<Token> getAllTokensToday(Integer serviceId, String statusFilter) {
        List<Token> list = new ArrayList<>();
        StringBuilder sb = new StringBuilder();
        sb.append("SELECT t.token_id, t.token_number, t.user_id, t.service_id, t.token_date, ")
          .append("t.created_at, t.start_time, t.completed_at, t.status, t.notes, ")
          .append("u.name AS user_name, u.email AS user_email, u.phone AS user_phone, ")
          .append("s.service_name, s.service_code, s.average_service_time ")
          .append("FROM tokens t ")
          .append("JOIN users u ON t.user_id = u.user_id ")
          .append("JOIN services s ON t.service_id = s.service_id ")
          .append("WHERE t.token_date = CURRENT_DATE() ");

        if (serviceId != null && serviceId > 0) {
            sb.append("AND t.service_id = ? ");
        }
        if (statusFilter != null && !statusFilter.trim().isEmpty() && !"ALL".equalsIgnoreCase(statusFilter)) {
            sb.append("AND t.status = ? ");
        }

        sb.append("ORDER BY FIELD(t.status, 'SERVING', 'WAITING', 'COMPLETED', 'CANCELLED'), t.created_at DESC");

        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DatabaseConnection.getConnection();
            ps = conn.prepareStatement(sb.toString());
            int idx = 1;
            if (serviceId != null && serviceId > 0) {
                ps.setInt(idx++, serviceId);
            }
            if (statusFilter != null && !statusFilter.trim().isEmpty() && !"ALL".equalsIgnoreCase(statusFilter)) {
                ps.setString(idx++, statusFilter.trim().toUpperCase());
            }

            rs = ps.executeQuery();
            while (rs.next()) {
                Token t = mapResultSet(rs);
                if (t.isActive()) {
                    populateQueueMetrics(t);
                }
                list.add(t);
            }
        } catch (SQLException e) {
            System.err.println("[TokenDAO.getAllTokensToday] Error: " + e.getMessage());
        } finally {
            DatabaseConnection.close(rs, ps, conn);
        }
        return list;
    }

    /**
     * Executes the FIFO "Call Next Token" operation.
     * Prevents calling if another token is currently being served at the counter.
     */
    public synchronized boolean callNextToken(int serviceId) throws SQLException {
        Connection conn = null;
        PreparedStatement psCheck = null;
        PreparedStatement psFind = null;
        PreparedStatement psUpdate = null;
        ResultSet rsCheck = null;
        ResultSet rsFind = null;

        try {
            conn = DatabaseConnection.getConnection();
            conn.setAutoCommit(false);

            // 1. Check if a token is already serving for this service
            String checkSql = "SELECT token_number FROM tokens WHERE service_id = ? AND status = 'SERVING' AND token_date = CURRENT_DATE() LIMIT 1 FOR UPDATE";
            psCheck = conn.prepareStatement(checkSql);
            psCheck.setInt(1, serviceId);
            rsCheck = psCheck.executeQuery();
            if (rsCheck.next()) {
                String currentServing = rsCheck.getString("token_number");
                conn.rollback();
                throw new IllegalStateException("Service counter is already serving Token " + currentServing + ". Please complete or cancel it before calling next.");
            }

            // 2. Identify earliest WAITING token in FIFO order
            String findSql = "SELECT token_id FROM tokens WHERE service_id = ? AND status = 'WAITING' AND token_date = CURRENT_DATE() ORDER BY created_at ASC, token_id ASC LIMIT 1 FOR UPDATE";
            psFind = conn.prepareStatement(findSql);
            psFind.setInt(1, serviceId);
            rsFind = psFind.executeQuery();

            if (!rsFind.next()) {
                conn.rollback();
                return false; // No tokens waiting
            }

            int nextTokenId = rsFind.getInt("token_id");

            // 3. Update status to SERVING and record start time
            String updateSql = "UPDATE tokens SET status = 'SERVING', start_time = NOW() WHERE token_id = ?";
            psUpdate = conn.prepareStatement(updateSql);
            psUpdate.setInt(1, nextTokenId);
            int affected = psUpdate.executeUpdate();

            if (affected > 0) {
                conn.commit();
                return true;
            } else {
                conn.rollback();
                return false;
            }
        } catch (SQLException e) {
            if (conn != null) {
                try { conn.rollback(); } catch (SQLException ignored) {}
            }
            throw e;
        } finally {
            DatabaseConnection.close(rsCheck, rsFind, psCheck, psFind, psUpdate, conn);
        }
    }

    /**
     * Completes service for a token.
     * Calculates actual service duration and records it into service_records table.
     */
    public synchronized boolean completeToken(int tokenId) throws SQLException {
        Connection conn = null;
        PreparedStatement psGet = null;
        PreparedStatement psUpdate = null;
        PreparedStatement psRecord = null;
        ResultSet rsGet = null;

        try {
            conn = DatabaseConnection.getConnection();
            conn.setAutoCommit(false);

            String getSql = "SELECT token_id, service_id, status, created_at, start_time FROM tokens WHERE token_id = ? FOR UPDATE";
            psGet = conn.prepareStatement(getSql);
            psGet.setInt(1, tokenId);
            rsGet = psGet.executeQuery();

            if (!rsGet.next()) {
                conn.rollback();
                return false;
            }

            int serviceId = rsGet.getInt("service_id");
            Timestamp startTime = rsGet.getTimestamp("start_time");
            Timestamp createdAt = rsGet.getTimestamp("created_at");

            if (startTime == null) {
                startTime = createdAt != null ? createdAt : new Timestamp(System.currentTimeMillis());
            }

            long elapsedSeconds = Math.max(30, (System.currentTimeMillis() - startTime.getTime()) / 1000);
            double durationMinutes = Math.round((elapsedSeconds / 60.0) * 100.0) / 100.0;
            if (durationMinutes < 1.0) {
                durationMinutes = 2.0; // Reasonable default for fast UI demos
            }

            // Update token status
            String updateSql = "UPDATE tokens SET status = 'COMPLETED', completed_at = NOW() WHERE token_id = ?";
            psUpdate = conn.prepareStatement(updateSql);
            psUpdate.setInt(1, tokenId);
            int affected = psUpdate.executeUpdate();

            if (affected > 0) {
                // Insert into service_records
                String recordSql = "INSERT INTO service_records (token_id, service_id, actual_service_time, completion_date) VALUES (?, ?, ?, NOW())";
                psRecord = conn.prepareStatement(recordSql);
                psRecord.setInt(1, tokenId);
                psRecord.setInt(2, serviceId);
                psRecord.setDouble(3, durationMinutes);
                psRecord.executeUpdate();

                conn.commit();
                return true;
            } else {
                conn.rollback();
                return false;
            }
        } catch (SQLException e) {
            if (conn != null) {
                try { conn.rollback(); } catch (SQLException ignored) {}
            }
            throw e;
        } finally {
            DatabaseConnection.close(rsGet, psGet, psUpdate, psRecord, conn);
        }
    }

    /**
     * Cancels an active token.
     */
    public synchronized boolean cancelToken(int tokenId, int userId, boolean isAdminOrStaff) throws SQLException {
        Connection conn = null;
        PreparedStatement ps = null;

        try {
            conn = DatabaseConnection.getConnection();
            StringBuilder sql = new StringBuilder("UPDATE tokens SET status = 'CANCELLED' WHERE token_id = ? AND status IN ('WAITING', 'SERVING') ");
            if (!isAdminOrStaff) {
                sql.append("AND user_id = ? ");
            }

            ps = conn.prepareStatement(sql.toString());
            ps.setInt(1, tokenId);
            if (!isAdminOrStaff) {
                ps.setInt(2, userId);
            }

            return ps.executeUpdate() > 0;
        } finally {
            DatabaseConnection.close(ps, conn);
        }
    }

    /**
     * Computes real-time dynamic queue metrics for a token:
     * - Queue position
     * - Number of customers ahead
     * - Estimated waiting time based on actual service records and remaining time
     */
    public void populateQueueMetrics(Token token) {
        if (token == null) return;

        if (token.isServing()) {
            token.setQueuePosition(1);
            token.setCustomersAhead(0);
            token.setEstimatedWaitTimeMinutes(0);
            return;
        }

        if (!token.isWaiting()) {
            token.setQueuePosition(0);
            token.setCustomersAhead(0);
            token.setEstimatedWaitTimeMinutes(0);
            return;
        }

        int serviceId = token.getServiceId();
        double avgServiceTime = serviceDAO.getEffectiveAverageServiceTime(serviceId, token.getAverageServiceTime());

        Connection conn = null;
        PreparedStatement psCount = null;
        PreparedStatement psServing = null;
        ResultSet rsCount = null;
        ResultSet rsServing = null;

        int customersAheadWaiting = 0;
        boolean hasServingCustomer = false;
        long elapsedServingSeconds = 0;

        try {
            conn = DatabaseConnection.getConnection();

            // 1. Count WAITING customers ahead (registered earlier today for this service)
            String countSql = "SELECT COUNT(*) FROM tokens WHERE service_id = ? AND status = 'WAITING' " +
                              "AND token_date = CURRENT_DATE() AND (created_at < ? OR (created_at = ? AND token_id < ?))";
            psCount = conn.prepareStatement(countSql);
            psCount.setInt(1, serviceId);
            psCount.setTimestamp(2, token.getCreatedAt());
            psCount.setTimestamp(3, token.getCreatedAt());
            psCount.setInt(4, token.getTokenId());
            rsCount = psCount.executeQuery();
            if (rsCount.next()) {
                customersAheadWaiting = rsCount.getInt(1);
            }

            // 2. Check if a customer is currently SERVING for this service
            String servingSql = "SELECT start_time FROM tokens WHERE service_id = ? AND status = 'SERVING' AND token_date = CURRENT_DATE() LIMIT 1";
            psServing = conn.prepareStatement(servingSql);
            psServing.setInt(1, serviceId);
            rsServing = psServing.executeQuery();
            if (rsServing.next()) {
                hasServingCustomer = true;
                Timestamp st = rsServing.getTimestamp("start_time");
                if (st != null) {
                    elapsedServingSeconds = Math.max(0, (System.currentTimeMillis() - st.getTime()) / 1000);
                }
            }

            // Calculation according to formula:
            // Estimated Waiting Time = Remaining time of serving customer + (Customers ahead waiting * avg service time)
            int totalCustomersAhead = customersAheadWaiting + (hasServingCustomer ? 1 : 0);
            int queuePosition = totalCustomersAhead + 1;

            double remainingServingMinutes = 0;
            if (hasServingCustomer) {
                double elapsedMinutes = elapsedServingSeconds / 60.0;
                remainingServingMinutes = Math.max(1.0, avgServiceTime - elapsedMinutes);
            }

            double totalWaitMinutes = remainingServingMinutes + (customersAheadWaiting * avgServiceTime);
            int estimatedWaitTimeMinutes = (int) Math.round(totalWaitMinutes);

            if (estimatedWaitTimeMinutes < 1 && totalCustomersAhead > 0) {
                estimatedWaitTimeMinutes = 1;
            }

            token.setCustomersAhead(totalCustomersAhead);
            token.setQueuePosition(queuePosition);
            token.setEstimatedWaitTimeMinutes(estimatedWaitTimeMinutes);

        } catch (SQLException e) {
            System.err.println("[TokenDAO.populateQueueMetrics] Error: " + e.getMessage());
        } finally {
            DatabaseConnection.close(rsCount, rsServing, psCount, psServing, conn);
        }
    }

    /**
     * Returns the count of WAITING tokens for a service today.
     */
    public int getWaitingCountForService(int serviceId) {
        String sql = "SELECT COUNT(*) FROM tokens WHERE service_id = ? AND status = 'WAITING' AND token_date = CURRENT_DATE()";
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        try {
            conn = DatabaseConnection.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, serviceId);
            rs = ps.executeQuery();
            if (rs.next()) {
                return rs.getInt(1);
            }
        } catch (SQLException e) {
            System.err.println("[TokenDAO.getWaitingCountForService] Error: " + e.getMessage());
        } finally {
            DatabaseConnection.close(rs, ps, conn);
        }
        return 0;
    }

    /**
     * Estimates waiting time (in minutes) for a new customer joining this service queue now.
     */
    public int getEstimatedWaitTimeForNewCustomer(int serviceId) {
        ServiceEntity svc = serviceDAO.getServiceById(serviceId);
        int defaultTime = (svc != null) ? svc.getAverageServiceTime() : 10;
        double avgTime = serviceDAO.getEffectiveAverageServiceTime(serviceId, defaultTime);

        int waitingCount = getWaitingCountForService(serviceId);
        Token servingToken = getCurrentlyServingToken(serviceId);

        double remainingServing = 0;
        if (servingToken != null && servingToken.getStartTime() != null) {
            long elapsedSeconds = Math.max(0, (System.currentTimeMillis() - servingToken.getStartTime().getTime()) / 1000);
            double elapsedMins = elapsedSeconds / 60.0;
            remainingServing = Math.max(1.0, avgTime - elapsedMins);
        }

        double totalWait = remainingServing + (waitingCount * avgTime);
        int estWait = (int) Math.round(totalWait);
        return (estWait < 1 && (waitingCount > 0 || servingToken != null)) ? 1 : estWait;
    }

    private Token mapResultSet(ResultSet rs) throws SQLException {
        Token t = new Token();
        t.setTokenId(rs.getInt("token_id"));
        t.setTokenNumber(rs.getString("token_number"));
        t.setUserId(rs.getInt("user_id"));
        t.setServiceId(rs.getInt("service_id"));
        t.setTokenDate(rs.getDate("token_date"));
        t.setCreatedAt(rs.getTimestamp("created_at"));
        t.setStartTime(rs.getTimestamp("start_time"));
        t.setCompletedAt(rs.getTimestamp("completed_at"));
        t.setStatus(rs.getString("status"));
        t.setNotes(rs.getString("notes"));

        t.setUserName(rs.getString("user_name"));
        t.setUserEmail(rs.getString("user_email"));
        t.setUserPhone(rs.getString("user_phone"));
        t.setServiceName(rs.getString("service_name"));
        t.setServiceCode(rs.getString("service_code"));
        t.setAverageServiceTime(rs.getInt("average_service_time"));
        return t;
    }
}
