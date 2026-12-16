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
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.sql.SQLException;
import java.util.List;

/**
 * Handles Token generation, live tracking, history, and cancellation requests from customers.
 */
@WebServlet(name = "TokenServlet", urlPatterns = {"/customer/token"})
public class TokenServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private final TokenDAO tokenDAO = new TokenDAO();
    private final ServiceDAO serviceDAO = new ServiceDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        User currentUser = (User) session.getAttribute("currentUser");
        String action = request.getParameter("action");

        // 1. DEDICATED HISTORY PAGE
        if ("history".equalsIgnoreCase(action)) {
            List<Token> history = tokenDAO.getAllTokensByUser(currentUser.getUserId());
            int completedCount = 0;
            int cancelledCount = 0;
            int waitingCount = 0;
            for (Token t : history) {
                if (t.isCompleted()) completedCount++;
                else if (t.isCancelled()) cancelledCount++;
                else if (t.isWaiting() || t.isServing()) waitingCount++;
            }
            request.setAttribute("tokenHistory", history);
            request.setAttribute("completedCount", completedCount);
            request.setAttribute("cancelledCount", cancelledCount);
            request.setAttribute("waitingCount", waitingCount);
            request.getRequestDispatcher("/WEB-INF/views/customer/token-history.jsp").forward(request, response);
            return;
        }

        // 2. DEDICATED TRACK LIVE TOKEN PAGE
        if ("track".equalsIgnoreCase(action)) {
            Token activeToken = tokenDAO.getActiveTokenForUser(currentUser.getUserId());
            Token currentServingToken = null;
            if (activeToken != null) {
                currentServingToken = tokenDAO.getCurrentlyServingToken(activeToken.getServiceId());
            }
            request.setAttribute("activeToken", activeToken);
            request.setAttribute("currentServingToken", currentServingToken);
            request.getRequestDispatcher("/WEB-INF/views/customer/track-token.jsp").forward(request, response);
            return;
        }

        // 3. DEDICATED CREATE / GENERATE TOKEN PAGE
        if ("generate".equalsIgnoreCase(action)) {
            Token activeToken = tokenDAO.getActiveTokenForUser(currentUser.getUserId());
            List<ServiceEntity> activeServices = serviceDAO.getActiveServices();

            // Populate live waiting counts and estimated wait-time for each service
            for (ServiceEntity s : activeServices) {
                s.setActiveWaitingCount(tokenDAO.getWaitingCountForService(s.getServiceId()));
                s.setEstimatedWaitTime(tokenDAO.getEstimatedWaitTimeForNewCustomer(s.getServiceId()));
            }

            request.setAttribute("activeToken", activeToken);
            request.setAttribute("activeServices", activeServices);

            String error = request.getParameter("error");
            if ("duplicate_token".equals(error)) {
                request.setAttribute("errorMessage", "You already hold an active token for this service today. You cannot generate a duplicate active token.");
            } else if ("invalid_service".equals(error)) {
                request.setAttribute("errorMessage", "Please select a valid service counter.");
            } else if ("database_error".equals(error)) {
                request.setAttribute("errorMessage", "A database error occurred. Please try again.");
            }

            request.getRequestDispatcher("/WEB-INF/views/customer/generate-token.jsp").forward(request, response);
            return;
        }

        response.sendRedirect(request.getContextPath() + "/customer/dashboard");
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        User currentUser = (User) session.getAttribute("currentUser");
        String action = request.getParameter("action");

        if ("generate".equalsIgnoreCase(action)) {
            handleGenerateToken(request, response, currentUser);
        } else if ("cancel".equalsIgnoreCase(action)) {
            handleCancelToken(request, response, currentUser);
        } else {
            response.sendRedirect(request.getContextPath() + "/customer/dashboard");
        }
    }

    private void handleGenerateToken(HttpServletRequest request, HttpServletResponse response, User user)
            throws IOException, ServletException {

        String serviceIdStr = request.getParameter("serviceId");
        String notes = request.getParameter("notes");

        if (serviceIdStr == null || serviceIdStr.trim().isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/customer/token?action=generate&error=invalid_service");
            return;
        }

        try {
            int serviceId = Integer.parseInt(serviceIdStr.trim());

            if (tokenDAO.hasActiveToken(user.getUserId(), serviceId)) {
                // If user already has an active token for this service, take them straight to tracking it
                Token activeT = tokenDAO.getActiveTokenForUser(user.getUserId());
                if (activeT != null) {
                    response.sendRedirect(request.getContextPath() + "/customer/token?action=track&info=already_active");
                    return;
                }
            }

            Token token = tokenDAO.generateToken(user.getUserId(), serviceId, notes);
            if (token != null) {
                System.out.println("[TokenServlet] Token created successfully: " + token.getTokenNumber() + " for user " + user.getEmail());
                // Redirect directly to the Track view with newlyCreated celebration banner displaying wait time
                String url = request.getContextPath() + "/customer/token?action=track&newlyCreated=true" +
                        "&tokenId=" + token.getTokenId() +
                        "&tokenNum=" + URLEncoder.encode(token.getTokenNumber(), StandardCharsets.UTF_8) +
                        "&serviceName=" + URLEncoder.encode(token.getServiceName(), StandardCharsets.UTF_8) +
                        "&pos=" + token.getQueuePosition() +
                        "&ahead=" + token.getCustomersAhead() +
                        "&wait=" + token.getEstimatedWaitTimeMinutes();
                response.sendRedirect(url);
            } else {
                response.sendRedirect(request.getContextPath() + "/customer/token?action=generate&error=database_error");
            }
        } catch (IllegalStateException e) {
            response.sendRedirect(request.getContextPath() + "/customer/token?action=track&info=already_active");
        } catch (NumberFormatException e) {
            response.sendRedirect(request.getContextPath() + "/customer/token?action=generate&error=invalid_service");
        } catch (SQLException e) {
            System.err.println("[TokenServlet.handleGenerateToken] Error: " + e.getMessage());
            response.sendRedirect(request.getContextPath() + "/customer/token?action=generate&error=database_error");
        }
    }

    private void handleCancelToken(HttpServletRequest request, HttpServletResponse response, User user)
            throws IOException {

        String tokenIdStr = request.getParameter("tokenId");
        if (tokenIdStr != null && !tokenIdStr.trim().isEmpty()) {
            try {
                int tokenId = Integer.parseInt(tokenIdStr.trim());
                boolean cancelled = tokenDAO.cancelToken(tokenId, user.getUserId(), false);
                if (cancelled) {
                    response.sendRedirect(request.getContextPath() + "/customer/dashboard?msg=token_cancelled");
                    return;
                }
            } catch (Exception e) {
                System.err.println("[TokenServlet.handleCancelToken] Error: " + e.getMessage());
            }
        }
        response.sendRedirect(request.getContextPath() + "/customer/dashboard?error=cancel_failed");
    }
}
