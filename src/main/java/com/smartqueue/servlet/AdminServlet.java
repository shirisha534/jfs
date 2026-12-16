package com.smartqueue.servlet;

import com.smartqueue.dao.ReportDAO;
import com.smartqueue.dao.ServiceDAO;
import com.smartqueue.dao.TokenDAO;
import com.smartqueue.model.DashboardStats;
import com.smartqueue.model.ServiceEntity;
import com.smartqueue.model.Token;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.List;

/**
 * Controller for Admin/Staff Dashboard statistics and high-level operations.
 */
@WebServlet(name = "AdminServlet", urlPatterns = {"/admin/dashboard"})
public class AdminServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private final ReportDAO reportDAO = new ReportDAO();
    private final TokenDAO tokenDAO = new TokenDAO();
    private final ServiceDAO serviceDAO = new ServiceDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // 1. Fetch system dashboard metrics
        DashboardStats stats = reportDAO.getAdminDashboardStats();

        // 2. Fetch active tokens currently in queue across all services
        List<Token> activeQueue = tokenDAO.getActiveQueue(null);

        // 3. Fetch all services and annotate active waiting counters
        List<ServiceEntity> services = serviceDAO.getAllServices();
        for (ServiceEntity s : services) {
            int waitingCount = 0;
            for (Token t : activeQueue) {
                if (t.getServiceId() == s.getServiceId() && t.isWaiting()) {
                    waitingCount++;
                }
            }
            s.setActiveWaitingCount(waitingCount);
        }

        request.setAttribute("stats", stats);
        request.setAttribute("activeQueue", activeQueue);
        request.setAttribute("services", services);

        // Flash message handling
        handleFlashMessages(request);

        request.getRequestDispatcher("/WEB-INF/views/admin/dashboard.jsp").forward(request, response);
    }

    private void handleFlashMessages(HttpServletRequest request) {
        String msg = request.getParameter("msg");
        String error = request.getParameter("error");

        if ("role_mismatch".equals(error)) {
            request.setAttribute("errorMessage", "Notice: As an administrator/staff member, you have been routed to the staff operations dashboard.");
        }
        if ("called".equals(msg)) {
            request.setAttribute("successMessage", "Next waiting token has been called to the service counter!");
        } else if ("completed".equals(msg)) {
            request.setAttribute("successMessage", "Service completed successfully! Duration recorded and wait times updated.");
        } else if ("cancelled".equals(msg)) {
            request.setAttribute("successMessage", "Token cancelled successfully.");
        }
    }
}
