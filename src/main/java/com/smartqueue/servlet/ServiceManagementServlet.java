package com.smartqueue.servlet;

import com.smartqueue.dao.ServiceDAO;
import com.smartqueue.model.ServiceEntity;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.List;

/**
 * Controller for Service Category Configuration in the Admin panel.
 * Adds, edits, configures default service durations, and toggles active status.
 */
@WebServlet(name = "ServiceManagementServlet", urlPatterns = {"/admin/services"})
public class ServiceManagementServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private final ServiceDAO serviceDAO = new ServiceDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        List<ServiceEntity> services = serviceDAO.getAllServices();
        request.setAttribute("services", services);

        String editIdStr = request.getParameter("editId");
        if (editIdStr != null && !editIdStr.trim().isEmpty()) {
            try {
                int editId = Integer.parseInt(editIdStr.trim());
                ServiceEntity editService = serviceDAO.getServiceById(editId);
                request.setAttribute("editService", editService);
            } catch (NumberFormatException ignored) {}
        }

        handleFlashMessages(request);

        request.getRequestDispatcher("/WEB-INF/views/admin/services.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String action = request.getParameter("action");

        if ("add".equalsIgnoreCase(action)) {
            handleAddService(request, response);
        } else if ("edit".equalsIgnoreCase(action)) {
            handleEditService(request, response);
        } else if ("toggle".equalsIgnoreCase(action)) {
            handleToggleService(request, response);
        } else {
            response.sendRedirect(request.getContextPath() + "/admin/services");
        }
    }

    private void handleAddService(HttpServletRequest request, HttpServletResponse response) throws IOException {
        String name = request.getParameter("serviceName");
        String code = request.getParameter("serviceCode");
        String desc = request.getParameter("description");
        String timeStr = request.getParameter("averageServiceTime");

        if (name == null || name.trim().isEmpty() || code == null || code.trim().isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/admin/services?error=missing_fields");
            return;
        }

        int avgTime = 10;
        try {
            if (timeStr != null && !timeStr.trim().isEmpty()) {
                avgTime = Integer.parseInt(timeStr.trim());
            }
        } catch (NumberFormatException ignored) {}

        ServiceEntity s = new ServiceEntity();
        s.setServiceName(name.trim());
        s.setServiceCode(code.trim().toUpperCase());
        s.setDescription(desc != null ? desc.trim() : "");
        s.setAverageServiceTime(avgTime);
        s.setStatus("ACTIVE");

        boolean success = serviceDAO.addService(s);
        if (success) {
            response.sendRedirect(request.getContextPath() + "/admin/services?msg=added");
        } else {
            response.sendRedirect(request.getContextPath() + "/admin/services?error=add_failed");
        }
    }

    private void handleEditService(HttpServletRequest request, HttpServletResponse response) throws IOException {
        String idStr = request.getParameter("serviceId");
        String name = request.getParameter("serviceName");
        String code = request.getParameter("serviceCode");
        String desc = request.getParameter("description");
        String timeStr = request.getParameter("averageServiceTime");
        String status = request.getParameter("status");

        try {
            int serviceId = Integer.parseInt(idStr.trim());
            int avgTime = Integer.parseInt(timeStr.trim());

            ServiceEntity s = new ServiceEntity();
            s.setServiceId(serviceId);
            s.setServiceName(name.trim());
            s.setServiceCode(code.trim().toUpperCase());
            s.setDescription(desc != null ? desc.trim() : "");
            s.setAverageServiceTime(avgTime);
            s.setStatus(status != null ? status.trim().toUpperCase() : "ACTIVE");

            boolean success = serviceDAO.updateService(s);
            if (success) {
                response.sendRedirect(request.getContextPath() + "/admin/services?msg=updated");
                return;
            }
        } catch (Exception e) {
            System.err.println("[ServiceManagementServlet.handleEditService] Error: " + e.getMessage());
        }
        response.sendRedirect(request.getContextPath() + "/admin/services?error=update_failed");
    }

    private void handleToggleService(HttpServletRequest request, HttpServletResponse response) throws IOException {
        String idStr = request.getParameter("serviceId");
        String status = request.getParameter("status");

        try {
            int serviceId = Integer.parseInt(idStr.trim());
            String newStatus = "ACTIVE".equalsIgnoreCase(status) ? "INACTIVE" : "ACTIVE";
            boolean success = serviceDAO.toggleServiceStatus(serviceId, newStatus);
            if (success) {
                response.sendRedirect(request.getContextPath() + "/admin/services?msg=toggled");
                return;
            }
        } catch (Exception e) {
            System.err.println("[ServiceManagementServlet.handleToggleService] Error: " + e.getMessage());
        }
        response.sendRedirect(request.getContextPath() + "/admin/services?error=toggle_failed");
    }

    private void handleFlashMessages(HttpServletRequest request) {
        String msg = request.getParameter("msg");
        String error = request.getParameter("error");

        if ("added".equals(msg)) {
            request.setAttribute("successMessage", "New service category created successfully!");
        } else if ("updated".equals(msg)) {
            request.setAttribute("successMessage", "Service category details updated successfully!");
        } else if ("toggled".equals(msg)) {
            request.setAttribute("successMessage", "Service category status updated successfully!");
        }

        if ("missing_fields".equals(error)) {
            request.setAttribute("errorMessage", "Service name and service code are required fields.");
        } else if ("add_failed".equals(error)) {
            request.setAttribute("errorMessage", "Failed to add service. The name or code may already exist.");
        }
    }
}
