package com.smartqueue.servlet;

import com.smartqueue.dao.ReportDAO;
import com.smartqueue.dao.TokenDAO;
import com.smartqueue.model.DashboardStats;
import com.smartqueue.model.Token;
import com.smartqueue.model.User;
import com.smartqueue.util.JsonUtil;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.io.PrintWriter;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/**
 * Lightweight JSON API Endpoint for AJAX Polling and Real-Time Dashboard Updates.
 * Allows client browsers to refresh queue statistics and customer token status automatically.
 */
@WebServlet(name = "QueueApiServlet", urlPatterns = {"/api/queue-status"})
public class QueueApiServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private final TokenDAO tokenDAO = new TokenDAO();
    private final ReportDAO reportDAO = new ReportDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        response.setContentType("application/json; charset=UTF-8");
        response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
        response.setHeader("Pragma", "no-cache");
        response.setDateHeader("Expires", 0);

        String mode = request.getParameter("mode");
        Map<String, Object> jsonMap = new LinkedHashMap<>();

        if ("customer".equalsIgnoreCase(mode)) {
            handleCustomerApi(request, jsonMap);
        } else if ("admin".equalsIgnoreCase(mode)) {
            handleAdminApi(request, jsonMap);
        } else {
            jsonMap.put("error", "Invalid or missing mode parameter.");
        }

        try (PrintWriter out = response.getWriter()) {
            out.print(JsonUtil.toJson(jsonMap));
            out.flush();
        }
    }

    private void handleCustomerApi(HttpServletRequest request, Map<String, Object> jsonMap) {
        HttpSession session = request.getSession(false);
        User currentUser = (session != null) ? (User) session.getAttribute("currentUser") : null;

        int userId = 0;
        if (currentUser != null) {
            userId = currentUser.getUserId();
        } else {
            String uidStr = request.getParameter("userId");
            if (uidStr != null) {
                try {
                    userId = Integer.parseInt(uidStr.trim());
                } catch (NumberFormatException ignored) {}
            }
        }

        if (userId <= 0) {
            jsonMap.put("authenticated", false);
            jsonMap.put("hasActiveToken", false);
            return;
        }

        jsonMap.put("authenticated", true);
        Token activeToken = tokenDAO.getActiveTokenForUser(userId);

        if (activeToken != null) {
            jsonMap.put("hasActiveToken", true);
            jsonMap.put("tokenId", activeToken.getTokenId());
            jsonMap.put("tokenNumber", activeToken.getTokenNumber());
            jsonMap.put("status", activeToken.getStatus());
            jsonMap.put("serviceName", activeToken.getServiceName());
            jsonMap.put("serviceCode", activeToken.getServiceCode());
            jsonMap.put("queuePosition", activeToken.getQueuePosition());
            jsonMap.put("customersAhead", activeToken.getCustomersAhead());
            jsonMap.put("estimatedWaitTimeMinutes", activeToken.getEstimatedWaitTimeMinutes());

            Token servingToken = tokenDAO.getCurrentlyServingToken(activeToken.getServiceId());
            jsonMap.put("currentlyServing", servingToken != null ? servingToken.getTokenNumber() : "None (Idle)");
        } else {
            jsonMap.put("hasActiveToken", false);
        }
    }

    private void handleAdminApi(HttpServletRequest request, Map<String, Object> jsonMap) {
        String serviceIdStr = request.getParameter("serviceId");
        Integer serviceId = null;
        if (serviceIdStr != null && !serviceIdStr.trim().isEmpty() && !"ALL".equalsIgnoreCase(serviceIdStr)) {
            try {
                serviceId = Integer.parseInt(serviceIdStr.trim());
            } catch (NumberFormatException ignored) {}
        }

        DashboardStats stats = reportDAO.getAdminDashboardStats();
        Map<String, Object> statsMap = new LinkedHashMap<>();
        statsMap.put("totalToday", stats.getTotalTokensToday());
        statsMap.put("waitingToday", stats.getWaitingCustomersToday());
        statsMap.put("servingToday", stats.getCurrentlyServingToday());
        statsMap.put("completedToday", stats.getCompletedTokensToday());
        statsMap.put("cancelledToday", stats.getCancelledTokensToday());
        statsMap.put("avgServiceTime", stats.getAverageServiceTimeMinutes());
        statsMap.put("avgWaitTime", stats.getAverageWaitTimeMinutes());
        jsonMap.put("stats", statsMap);

        List<Token> activeQueue = tokenDAO.getActiveQueue(serviceId);
        List<Map<String, Object>> queueList = new ArrayList<>();
        for (Token t : activeQueue) {
            Map<String, Object> item = new LinkedHashMap<>();
            item.put("tokenId", t.getTokenId());
            item.put("tokenNumber", t.getTokenNumber());
            item.put("userName", t.getUserName());
            item.put("serviceName", t.getServiceName());
            item.put("status", t.getStatus());
            item.put("queuePosition", t.getQueuePosition());
            item.put("customersAhead", t.getCustomersAhead());
            item.put("estimatedWaitTimeMinutes", t.getEstimatedWaitTimeMinutes());
            item.put("createdAt", t.getCreatedAt() != null ? t.getCreatedAt().toString() : "");
            queueList.add(item);
        }
        jsonMap.put("queue", queueList);
        jsonMap.put("activeCount", activeQueue.size());
    }
}
