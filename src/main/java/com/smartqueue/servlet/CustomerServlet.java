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
import java.util.List;

/**
 * Controller for Customer Dashboard view and core customer metrics.
 */
@WebServlet(name = "CustomerServlet", urlPatterns = {"/customer/dashboard"})
public class CustomerServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private final TokenDAO tokenDAO = new TokenDAO();
    private final ServiceDAO serviceDAO = new ServiceDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        User currentUser = (User) session.getAttribute("currentUser");

        // 1. Fetch active token for this customer today
        Token activeToken = tokenDAO.getActiveTokenForUser(currentUser.getUserId());
        Token currentServingToken = null;
        if (activeToken != null) {
            currentServingToken = tokenDAO.getCurrentlyServingToken(activeToken.getServiceId());
        }

        // 2. Fetch available active services for booking with live wait time estimates
        List<ServiceEntity> activeServices = serviceDAO.getActiveServices();
        for (ServiceEntity s : activeServices) {
            s.setActiveWaitingCount(tokenDAO.getWaitingCountForService(s.getServiceId()));
            s.setEstimatedWaitTime(tokenDAO.getEstimatedWaitTimeForNewCustomer(s.getServiceId()));
        }

        // 3. Fetch recent token history
        List<Token> tokenHistory = tokenDAO.getAllTokensByUser(currentUser.getUserId());
        int totalTokensCount = (tokenHistory != null) ? tokenHistory.size() : 0;

        request.setAttribute("activeToken", activeToken);
        request.setAttribute("currentServingToken", currentServingToken);
        request.setAttribute("activeServices", activeServices);
        request.setAttribute("tokenHistory", tokenHistory);
        request.setAttribute("totalTokensCount", totalTokensCount);

        // Flash message handling
        handleFlashMessages(request);

        request.getRequestDispatcher("/WEB-INF/views/customer/dashboard.jsp").forward(request, response);
    }

    private void handleFlashMessages(HttpServletRequest request) {
        String msg = request.getParameter("msg");
        String error = request.getParameter("error");

        if ("token_generated".equals(msg)) {
            request.setAttribute("successMessage", "Your token has been generated successfully! Please monitor your position in the queue.");
        } else if ("token_cancelled".equals(msg)) {
            request.setAttribute("successMessage", "Your token has been cancelled successfully. Queue positions have been recalculated.");
        }

        if ("duplicate_token".equals(error)) {
            request.setAttribute("errorMessage", "You already hold an active token for this service today. You cannot generate a duplicate active token.");
        } else if ("access_denied".equals(error)) {
            request.setAttribute("errorMessage", "Access denied: You do not have permission to view administrative pages.");
        }
    }
}
