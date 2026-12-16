<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.smartqueue.model.ServiceEntity" %>
<%@ page import="java.util.List" %>
<%
    String svcMgmtCtx = request.getContextPath();
    List<ServiceEntity> services = (List<ServiceEntity>) request.getAttribute("services");
    ServiceEntity editService = (ServiceEntity) request.getAttribute("editService");

    String successMessage = (String) request.getAttribute("successMessage");
    String errorMessage = (String) request.getAttribute("errorMessage");
%>
<jsp:include page="/WEB-INF/views/common/header.jsp">
    <jsp:param name="title" value="Service Categories - Smart Queue System" />
</jsp:include>

<jsp:include page="/WEB-INF/views/common/admin-navbar.jsp" />

<div class="admin-wrapper">
    <jsp:include page="/WEB-INF/views/common/admin-sidebar.jsp" />

    <main class="admin-content">
        <!-- Notification Alerts -->
        <% if (successMessage != null && !successMessage.isEmpty()) { %>
            <div class="alert alert-success alert-dismissible fade show d-flex align-items-center mb-4" role="alert">
                <i class="fa-solid fa-circle-check fs-5 me-2"></i>
                <div><%= successMessage %></div>
                <button type="button" class="btn-close ms-auto" data-bs-dismiss="alert"></button>
            </div>
        <% } %>

        <% if (errorMessage != null && !errorMessage.isEmpty()) { %>
            <div class="alert alert-danger alert-dismissible fade show d-flex align-items-center mb-4" role="alert">
                <i class="fa-solid fa-triangle-exclamation fs-5 me-2"></i>
                <div><%= errorMessage %></div>
                <button type="button" class="btn-close ms-auto" data-bs-dismiss="alert"></button>
            </div>
        <% } %>

        <div class="d-flex flex-column flex-md-row justify-content-between align-items-md-center gap-3 mb-4">
            <div>
                <h3 class="fw-bold mb-1">Service Categories Management</h3>
                <p class="text-muted small mb-0">Configure service counters, default average service durations, and availability</p>
            </div>
            <div>
                <button type="button" class="btn btn-primary shadow-sm" data-bs-toggle="modal" data-bs-target="#addServiceModal">
                    <i class="fa-solid fa-plus me-1"></i> Add Service Category
                </button>
            </div>
        </div>

        <div class="card shadow-sm">
            <div class="table-responsive">
                <table class="table table-custom align-middle">
                    <thead>
                        <tr>
                            <th>ID</th>
                            <th>Code</th>
                            <th>Category Name</th>
                            <th>Description</th>
                            <th>Default Duration</th>
                            <th>Calculated Avg (Actual)</th>
                            <th>Status</th>
                            <th class="text-end">Actions</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% if (services != null && !services.isEmpty()) {
                            for (ServiceEntity s : services) { %>
                                <tr>
                                    <td><span class="badge bg-light text-dark">#<%= s.getServiceId() %></span></td>
                                    <td><span class="badge bg-primary text-white fw-bold px-2 py-1"><%= s.getServiceCode() %></span></td>
                                    <td class="fw-semibold text-dark"><%= s.getServiceName() %></td>
                                    <td class="small text-muted"><%= s.getDescription() %></td>
                                    <td><%= s.getAverageServiceTime() %> mins</td>
                                    <td>
                                        <span class="badge bg-info-subtle text-info fw-bold">
                                            <%= s.getCalculatedAvgServiceTime() %> mins
                                        </span>
                                    </td>
                                    <td>
                                        <% if (s.isActive()) { %>
                                            <span class="badge bg-success-subtle text-success fw-bold">ACTIVE</span>
                                        <% } else { %>
                                            <span class="badge bg-secondary text-white">INACTIVE</span>
                                        <% } %>
                                    </td>
                                    <td class="text-end text-nowrap">
                                        <a href="<%= svcMgmtCtx %>/admin/services?editId=<%= s.getServiceId() %>" class="btn btn-sm btn-outline-primary px-2" title="Edit Service">
                                            <i class="fa-solid fa-pen-to-square"></i>
                                        </a>

                                        <form action="<%= svcMgmtCtx %>/admin/services" method="post" class="d-inline"
                                              onsubmit="return confirmAction('Toggle availability status for <%= s.getServiceName() %>?');">
                                            <input type="hidden" name="action" value="toggle">
                                            <input type="hidden" name="serviceId" value="<%= s.getServiceId() %>">
                                            <input type="hidden" name="status" value="<%= s.getStatus() %>">
                                            <button type="submit" class="btn btn-sm <%= s.isActive() ? "btn-outline-warning" : "btn-outline-success" %> px-2 ms-1" 
                                                    title="<%= s.isActive() ? "Disable" : "Enable" %> Service">
                                                <i class="fa-solid <%= s.isActive() ? "fa-eye-slash" : "fa-eye" %>"></i>
                                            </button>
                                        </form>
                                    </td>
                                </tr>
                        <%  }
                           } else { %>
                            <tr>
                                <td colspan="8" class="text-center py-5 text-muted">
                                    No service categories found.
                                </td>
                            </tr>
                        <% } %>
                    </tbody>
                </table>
            </div>
        </div>

    </main>
</div>

<!-- Modal: Add Service -->
<div class="modal fade" id="addServiceModal" tabindex="-1">
    <div class="modal-dialog">
        <div class="modal-content">
            <form action="<%= svcMgmtCtx %>/admin/services" method="post">
                <input type="hidden" name="action" value="add">
                <div class="modal-header">
                    <h5 class="modal-title fw-bold">Create New Service Category</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                </div>
                <div class="modal-body">
                    <div class="mb-3">
                        <label for="serviceName" class="form-label small fw-semibold">Service Name</label>
                        <input type="text" class="form-control" id="serviceName" name="serviceName" placeholder="e.g. Loan Application & Advisory" required>
                    </div>
                    <div class="mb-3">
                        <label for="serviceCode" class="form-label small fw-semibold">Service Code (Prefix for tokens)</label>
                        <input type="text" class="form-control text-uppercase" id="serviceCode" name="serviceCode" placeholder="e.g. LOAN" maxlength="10" required>
                        <div class="form-text small">Used to prefix token numbers, e.g., LOAN-101.</div>
                    </div>
                    <div class="mb-3">
                        <label for="averageServiceTime" class="form-label small fw-semibold">Default Average Service Time (Minutes)</label>
                        <input type="number" class="form-control" id="averageServiceTime" name="averageServiceTime" value="10" min="1" max="120" required>
                    </div>
                    <div class="mb-3">
                        <label for="description" class="form-label small fw-semibold">Description</label>
                        <textarea class="form-control" id="description" name="description" rows="2" placeholder="Brief description of the counter service..."></textarea>
                    </div>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cancel</button>
                    <button type="submit" class="btn btn-primary">Create Service</button>
                </div>
            </form>
        </div>
    </div>
</div>

<!-- Modal: Edit Service (If editId present) -->
<% if (editService != null) { %>
    <div class="modal fade show d-block" tabindex="-1" style="background: rgba(0,0,0,0.5);">
        <div class="modal-dialog">
            <div class="modal-content">
                <form action="<%= svcMgmtCtx %>/admin/services" method="post">
                    <input type="hidden" name="action" value="edit">
                    <input type="hidden" name="serviceId" value="<%= editService.getServiceId() %>">
                    <div class="modal-header">
                        <h5 class="modal-title fw-bold">Edit Service Category</h5>
                        <a href="<%= svcMgmtCtx %>/admin/services" class="btn-close"></a>
                    </div>
                    <div class="modal-body">
                        <div class="mb-3">
                            <label class="form-label small fw-semibold">Service Name</label>
                            <input type="text" class="form-control" name="serviceName" value="<%= editService.getServiceName() %>" required>
                        </div>
                        <div class="mb-3">
                            <label class="form-label small fw-semibold">Service Code</label>
                            <input type="text" class="form-control text-uppercase" name="serviceCode" value="<%= editService.getServiceCode() %>" required>
                        </div>
                        <div class="mb-3">
                            <label class="form-label small fw-semibold">Default Average Duration (Mins)</label>
                            <input type="number" class="form-control" name="averageServiceTime" value="<%= editService.getAverageServiceTime() %>" min="1" max="120" required>
                        </div>
                        <div class="mb-3">
                            <label class="form-label small fw-semibold">Status</label>
                            <select class="form-select" name="status">
                                <option value="ACTIVE" <%= editService.isActive() ? "selected" : "" %>>ACTIVE</option>
                                <option value="INACTIVE" <%= !editService.isActive() ? "selected" : "" %>>INACTIVE</option>
                            </select>
                        </div>
                        <div class="mb-3">
                            <label class="form-label small fw-semibold">Description</label>
                            <textarea class="form-control" name="description" rows="2"><%= editService.getDescription() != null ? editService.getDescription() : "" %></textarea>
                        </div>
                    </div>
                    <div class="modal-footer">
                        <a href="<%= svcMgmtCtx %>/admin/services" class="btn btn-secondary">Cancel</a>
                        <button type="submit" class="btn btn-primary">Save Changes</button>
                    </div>
                </form>
            </div>
        </div>
    </div>
<% } %>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />
