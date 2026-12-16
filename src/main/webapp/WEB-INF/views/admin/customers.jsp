<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.smartqueue.model.User" %>
<%@ page import="com.smartqueue.model.Token" %>
<%@ page import="java.util.List" %>
<%
    String custMgmtCtx = request.getContextPath();
    List<User> customers = (List<User>) request.getAttribute("customers");
    User selectedCustomer = (User) request.getAttribute("selectedCustomer");
    List<Token> customerTokens = (List<Token>) request.getAttribute("customerTokens");
    String searchQuery = (String) request.getAttribute("searchQuery");
%>
<jsp:include page="/WEB-INF/views/common/header.jsp">
    <jsp:param name="title" value="Customer Directory - Smart Queue System" />
</jsp:include>

<jsp:include page="/WEB-INF/views/common/admin-navbar.jsp" />

<div class="admin-wrapper">
    <jsp:include page="/WEB-INF/views/common/admin-sidebar.jsp" />

    <main class="admin-content">
        <div class="d-flex flex-column flex-md-row justify-content-between align-items-md-center gap-3 mb-4">
            <div>
                <h3 class="fw-bold mb-1">Customer Management</h3>
                <p class="text-muted small mb-0">Browse registered customer profiles and inspect service histories</p>
            </div>
        </div>

        <!-- SEARCH BAR -->
        <div class="card p-3 mb-4 shadow-sm">
            <form action="<%= custMgmtCtx %>/admin/customers" method="get" class="row g-2 align-items-center">
                <div class="col-md-9">
                    <div class="input-group">
                        <span class="input-group-text bg-white text-muted"><i class="fa-solid fa-magnifying-glass"></i></span>
                        <input type="text" class="form-control" name="q" value="<%= searchQuery != null ? searchQuery : "" %>" 
                               placeholder="Search customer by name, email, or phone number...">
                    </div>
                </div>
                <div class="col-md-3 d-flex gap-2">
                    <button type="submit" class="btn btn-primary w-100">
                        <i class="fa-solid fa-filter me-1"></i> Search
                    </button>
                    <% if (searchQuery != null && !searchQuery.isEmpty()) { %>
                        <a href="<%= custMgmtCtx %>/admin/customers" class="btn btn-outline-secondary">Clear</a>
                    <% } %>
                </div>
            </form>
        </div>

        <div class="row g-4">
            <!-- CUSTOMER LIST TABLE -->
            <div class="<%= selectedCustomer != null ? "col-lg-7" : "col-12" %>">
                <div class="card shadow-sm">
                    <div class="card-header bg-white py-3 d-flex justify-content-between align-items-center">
                        <div class="fw-bold fs-6 text-dark">
                            <i class="fa-solid fa-users text-primary me-2"></i> Registered Customers
                        </div>
                        <span class="badge bg-light text-secondary"><%= customers != null ? customers.size() : 0 %> Found</span>
                    </div>

                    <div class="table-responsive">
                        <table class="table table-custom align-middle">
                            <thead>
                                <tr>
                                    <th>ID</th>
                                    <th>Full Name</th>
                                    <th>Email</th>
                                    <th>Phone</th>
                                    <th>Joined Date</th>
                                    <th class="text-end">Action</th>
                                </tr>
                            </thead>
                            <tbody>
                                <% if (customers != null && !customers.isEmpty()) {
                                    for (User c : customers) {
                                        boolean isSelected = selectedCustomer != null && selectedCustomer.getUserId() == c.getUserId();
                                %>
                                        <tr class="<%= isSelected ? "table-primary bg-opacity-25" : "" %>">
                                            <td><span class="badge bg-light text-dark">#<%= c.getUserId() %></span></td>
                                            <td class="fw-semibold text-dark"><%= c.getName() %></td>
                                            <td><a href="mailto:<%= c.getEmail() %>" class="text-decoration-none"><%= c.getEmail() %></a></td>
                                            <td><%= c.getPhone() %></td>
                                            <td class="small text-muted"><%= c.getCreatedAt() %></td>
                                            <td class="text-end">
                                                <a href="<%= custMgmtCtx %>/admin/customers?customerId=<%= c.getUserId() %><%= (searchQuery != null && !searchQuery.isEmpty()) ? "&q=" + searchQuery : "" %>" 
                                                   class="btn btn-sm btn-outline-primary px-3">
                                                    <i class="fa-solid fa-clock-rotate-left me-1"></i> Tokens
                                                </a>
                                            </td>
                                        </tr>
                                <%  }
                                   } else { %>
                                    <tr>
                                        <td colspan="6" class="text-center py-5 text-muted">
                                            <i class="fa-solid fa-user-xmark fa-2x mb-3 text-secondary opacity-50"></i>
                                            <div class="fw-semibold">No Customers Found</div>
                                            <div class="small">Try adjusting your search keywords.</div>
                                        </td>
                                    </tr>
                                <% } %>
                            </tbody>
                        </table>
                    </div>
                </div>
            </div>

            <!-- SELECTED CUSTOMER TOKEN HISTORY PANEL -->
            <% if (selectedCustomer != null) { %>
                <div class="col-lg-5">
                    <div class="card shadow-sm">
                        <div class="card-header bg-white py-3 d-flex justify-content-between align-items-center">
                            <div>
                                <h6 class="fw-bold mb-0 text-dark">
                                    <i class="fa-solid fa-ticket text-primary me-2"></i> Tokens for <%= selectedCustomer.getName() %>
                                </h6>
                                <div class="small text-muted"><%= selectedCustomer.getEmail() %> &bull; <%= selectedCustomer.getPhone() %></div>
                            </div>
                            <a href="<%= custMgmtCtx %>/admin/customers" class="btn btn-sm btn-outline-secondary">
                                <i class="fa-solid fa-xmark"></i> Close
                            </a>
                        </div>

                        <div class="card-body p-0">
                            <div class="table-responsive" style="max-height: 480px;">
                                <table class="table table-custom align-middle small mb-0">
                                    <thead>
                                        <tr>
                                            <th>Token</th>
                                            <th>Service</th>
                                            <th>Date</th>
                                            <th>Status</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <% if (customerTokens != null && !customerTokens.isEmpty()) {
                                            for (Token tk : customerTokens) { %>
                                                <tr>
                                                    <td><span class="fw-bold text-primary"><%= tk.getTokenNumber() %></span></td>
                                                    <td><%= tk.getServiceName() %></td>
                                                    <td><%= tk.getTokenDate() %></td>
                                                    <td>
                                                        <% if (tk.isWaiting()) { %><span class="badge-status badge-waiting">WAITING</span><% }
                                                           else if (tk.isServing()) { %><span class="badge-status badge-serving">SERVING</span><% }
                                                           else if (tk.isCompleted()) { %><span class="badge-status badge-completed">COMPLETED</span><% }
                                                           else if (tk.isCancelled()) { %><span class="badge-status badge-cancelled">CANCELLED</span><% } %>
                                                    </td>
                                                </tr>
                                        <%  }
                                           } else { %>
                                            <tr>
                                                <td colspan="4" class="text-center py-4 text-muted">
                                                    No tokens generated by this customer yet.
                                                </td>
                                            </tr>
                                        <% } %>
                                    </tbody>
                                </table>
                            </div>
                        </div>
                    </div>
                </div>
            <% } %>
        </div>

    </main>
</div>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />
