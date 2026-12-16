package com.smartqueue.servlet;

import com.smartqueue.dao.ServiceDAO;
import com.smartqueue.dao.TokenDAO;
import com.smartqueue.model.ServiceEntity;
import com.smartqueue.model.Token;
import com.smartqueue.model.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.sql.SQLException;
import java.util.List;

/**
 * Controller for Real-Time Queue Management: FIFO Queue processing,
 * Call Next Token, Complete Service, and Staff Token Cancellation.
 */
@WebServlet(name = "QueueServlet", urlPatterns = {"/admin/queue"})
public class QueueServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private final TokenDAO tokenDAO = new TokenDAO();
    private final ServiceDAO serviceDAO = new ServiceDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String serviceIdStr = request.getParameter("serviceId");
        String statusFilter = request.getParameter("status");

        Integer serviceId = null;
        if (serviceIdStr != null && !serviceIdStr.trim().isEmpty() && !"ALL".equalsIgnoreCase(serviceIdStr)) {
            try {
                serviceId = Integer.parseInt(serviceIdStr.trim());
            } catch (NumberFormatException ignored) {}
        }

        // Active FIFO Queue
        List<Token> activeQueue = tokenDAO.getActiveQueue(serviceId);

        // All tokens today (history log for staff)
        List<Token> allTodayTokens = tokenDAO.getAllTokensToday(serviceId, statusFilter);

        // Currently serving token if a specific service is filtered
        Token currentServing = null;
        if (serviceId != null) {
            currentServing = tokenDAO.getCurrentlyServingToken(serviceId);
        }

        List<ServiceEntity> services = serviceDAO.getAllServices();

        request.setAttribute("activeQueue", activeQueue);
        request.setAttribute("allTodayTokens", allTodayTokens);
        request.setAttribute("currentServing", currentServing);
        request.setAttribute("services", services);
        request.setAttribute("selectedServiceId", serviceId);
        request.setAttribute("selectedStatus", statusFilter);

        handleFlashMessages(request);

        request.getRequestDispatcher("/WEB-INF/views/admin/queue-management.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        User adminUser = (User) session.getAttribute("currentUser");
        String action = request.getParameter("action");
        String serviceIdParam = request.getParameter("serviceId");

        String redirectUrl = request.getContextPath() + "/admin/queue";
        if (serviceIdParam != null && !serviceIdParam.trim().isEmpty()) {
            redirectUrl += "?serviceId=" + serviceIdParam.trim();
        }

        if ("call_next".equalsIgnoreCase(action)) {
            handleCallNext(request, response, redirectUrl);
        } else if ("complete".equalsIgnoreCase(action)) {
            handleComplete(request, response, redirectUrl);
        } else if ("cancel".equalsIgnoreCase(action)) {
            handleCancel(request, response, redirectUrl, adminUser);
        } else {
            response.sendRedirect(redirectUrl);
        }
    }

    private void handleCallNext(HttpServletRequest request, HttpServletResponse response, String redirectUrl)
            throws IOException {
        String serviceIdStr = request.getParameter("serviceId");
        if (serviceIdStr == null || serviceIdStr.trim().isEmpty()) {
            appendParamAndRedirect(response, redirectUrl, "error", "select_service");
            return;
        }

        try {
            int serviceId = Integer.parseInt(serviceIdStr.trim());
            boolean called = tokenDAO.callNextToken(serviceId);
            if (called) {
                appendParamAndRedirect(response, redirectUrl, "msg", "called");
            } else {
                appendParamAndRedirect(response, redirectUrl, "error", "queue_empty");
            }
        } catch (IllegalStateException e) {
            // Counter busy exception
            appendParamAndRedirect(response, redirectUrl, "error", "counter_busy");
        } catch (SQLException e) {
            System.err.println("[QueueServlet.handleCallNext] Error: " + e.getMessage());
            appendParamAndRedirect(response, redirectUrl, "error", "db_error");
        }
    }

    private void handleComplete(HttpServletRequest request, HttpServletResponse response, String redirectUrl)
            throws IOException {
        String tokenIdStr = request.getParameter("tokenId");
        if (tokenIdStr != null && !tokenIdStr.trim().isEmpty()) {
            try {
                int tokenId = Integer.parseInt(tokenIdStr.trim());
                boolean completed = tokenDAO.completeToken(tokenId);
                if (completed) {
                    appendParamAndRedirect(response, redirectUrl, "msg", "completed");
                    return;
                }
            } catch (SQLException e) {
                System.err.println("[QueueServlet.handleComplete] Error: " + e.getMessage());
            }
        }
        appendParamAndRedirect(response, redirectUrl, "error", "complete_failed");
    }

    private void handleCancel(HttpServletRequest request, HttpServletResponse response, String redirectUrl, User adminUser)
            throws IOException {
        String tokenIdStr = request.getParameter("tokenId");
        if (tokenIdStr != null && !tokenIdStr.trim().isEmpty()) {
            try {
                int tokenId = Integer.parseInt(tokenIdStr.trim());
                boolean cancelled = tokenDAO.cancelToken(tokenId, adminUser.getUserId(), true);
                if (cancelled) {
                    appendParamAndRedirect(response, redirectUrl, "msg", "cancelled");
                    return;
                }
            } catch (SQLException e) {
                System.err.println("[QueueServlet.handleCancel] Error: " + e.getMessage());
            }
        }
        appendParamAndRedirect(response, redirectUrl, "error", "cancel_failed");
    }

    private void appendParamAndRedirect(HttpServletResponse response, String baseUrl, String key, String value) throws IOException {
        String separator = baseUrl.contains("?") ? "&" : "?";
        response.sendRedirect(baseUrl + separator + key + "=" + value);
    }

    private void handleFlashMessages(HttpServletRequest request) {
        String msg = request.getParameter("msg");
        String error = request.getParameter("error");

        if ("called".equals(msg)) {
            request.setAttribute("successMessage", "Earliest waiting token called to the service counter (FIFO order)!");
        } else if ("completed".equals(msg)) {
            request.setAttribute("successMessage", "Service marked completed! Actual duration recorded and queue recalculated.");
        } else if ("cancelled".equals(msg)) {
            request.setAttribute("successMessage", "Token cancelled successfully.");
        }

        if ("counter_busy".equals(error)) {
            request.setAttribute("errorMessage", "Cannot call next customer: A token is currently being served at this counter. Complete or cancel the active token first.");
        } else if ("queue_empty".equals(error)) {
            request.setAttribute("warningMessage", "No waiting customers in the queue for this service category.");
        } else if ("select_service".equals(error)) {
            request.setAttribute("errorMessage", "Please select a specific service category to call the next customer.");
        }
    }
}
