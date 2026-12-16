package com.smartqueue.servlet;

import com.smartqueue.dao.TokenDAO;
import com.smartqueue.dao.UserDAO;
import com.smartqueue.model.Token;
import com.smartqueue.model.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.List;

/**
 * Controller for Customer Management in the Admin panel.
 * Lists, searches, and inspects customer profiles and historical tokens.
 */
@WebServlet(name = "CustomerManagementServlet", urlPatterns = {"/admin/customers"})
public class CustomerManagementServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private final UserDAO userDAO = new UserDAO();
    private final TokenDAO tokenDAO = new TokenDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String searchQuery = request.getParameter("q");
        String customerIdStr = request.getParameter("customerId");

        // Search or fetch all customers
        List<User> customers = userDAO.searchCustomers(searchQuery);

        // If a specific customer is selected for inspection
        User selectedCustomer = null;
        List<Token> customerTokens = null;

        if (customerIdStr != null && !customerIdStr.trim().isEmpty()) {
            try {
                int customerId = Integer.parseInt(customerIdStr.trim());
                selectedCustomer = userDAO.findById(customerId);
                if (selectedCustomer != null) {
                    customerTokens = tokenDAO.getAllTokensByUser(customerId);
                }
            } catch (NumberFormatException ignored) {}
        }

        request.setAttribute("customers", customers);
        request.setAttribute("searchQuery", searchQuery);
        request.setAttribute("selectedCustomer", selectedCustomer);
        request.setAttribute("customerTokens", customerTokens);

        request.getRequestDispatcher("/WEB-INF/views/admin/customers.jsp").forward(request, response);
    }
}
