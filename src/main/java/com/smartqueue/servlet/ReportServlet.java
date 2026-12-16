package com.smartqueue.servlet;

import com.smartqueue.dao.ReportDAO;
import com.smartqueue.dao.ServiceDAO;
import com.smartqueue.model.DailyReport;
import com.smartqueue.model.DashboardStats;
import com.smartqueue.model.ServiceEntity;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.io.PrintWriter;
import java.time.LocalDate;
import java.util.List;

/**
 * Controller for Analytical Reports and CSV Export.
 */
@WebServlet(name = "ReportServlet", urlPatterns = {"/admin/reports"})
public class ReportServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private final ReportDAO reportDAO = new ReportDAO();
    private final ServiceDAO serviceDAO = new ServiceDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String startDate = request.getParameter("startDate");
        String endDate = request.getParameter("endDate");
        String serviceIdStr = request.getParameter("serviceId");
        String export = request.getParameter("export");

        Integer serviceId = null;
        if (serviceIdStr != null && !serviceIdStr.trim().isEmpty() && !"ALL".equalsIgnoreCase(serviceIdStr)) {
            try {
                serviceId = Integer.parseInt(serviceIdStr.trim());
            } catch (NumberFormatException ignored) {}
        }

        // Default to current month if dates not provided
        if (startDate == null || startDate.trim().isEmpty()) {
            startDate = LocalDate.now().minusDays(30).toString();
        }
        if (endDate == null || endDate.trim().isEmpty()) {
            endDate = LocalDate.now().toString();
        }

        List<DailyReport> reports = reportDAO.getDailyReports(startDate, endDate, serviceId);
        List<ServiceEntity> services = serviceDAO.getAllServices();
        DashboardStats stats = reportDAO.getAdminDashboardStats();

        // Check if CSV Export requested
        if ("csv".equalsIgnoreCase(export)) {
            exportCsv(response, reports);
            return;
        }

        request.setAttribute("reports", reports);
        request.setAttribute("services", services);
        request.setAttribute("stats", stats);
        request.setAttribute("startDate", startDate);
        request.setAttribute("endDate", endDate);
        request.setAttribute("selectedServiceId", serviceId);

        request.getRequestDispatcher("/WEB-INF/views/admin/reports.jsp").forward(request, response);
    }

    private void exportCsv(HttpServletResponse response, List<DailyReport> reports) throws IOException {
        response.setContentType("text/csv; charset=UTF-8");
        response.setHeader("Content-Disposition", "attachment; filename=\"Queue_Report_" + LocalDate.now() + ".csv\"");

        try (PrintWriter writer = response.getWriter()) {
            writer.println("Date,Service Name,Total Tokens,Completed Tokens,Cancelled Tokens,Avg Wait Time (mins),Avg Service Duration (mins)");
            for (DailyReport r : reports) {
                writer.printf("\"%s\",\"%s\",%d,%d,%d,%.1f,%.1f%n",
                        r.getDate(),
                        r.getServiceName().replace("\"", "\"\""),
                        r.getTotalTokens(),
                        r.getCompletedTokens(),
                        r.getCancelledTokens(),
                        r.getAvgWaitTime(),
                        r.getAvgServiceDuration());
            }
            writer.flush();
        }
    }
}
