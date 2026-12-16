<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.smartqueue.model.DailyReport" %>
<%@ page import="com.smartqueue.model.ServiceEntity" %>
<%@ page import="com.smartqueue.model.DashboardStats" %>
<%@ page import="java.util.List" %>
<%
    String rptContext = request.getContextPath();
    List<DailyReport> reports = (List<DailyReport>) request.getAttribute("reports");
    List<ServiceEntity> services = (List<ServiceEntity>) request.getAttribute("services");
    DashboardStats stats = (DashboardStats) request.getAttribute("stats");
    if (stats == null) stats = new DashboardStats();

    String startDate = (String) request.getAttribute("startDate");
    String endDate = (String) request.getAttribute("endDate");
    Integer selectedServiceId = (Integer) request.getAttribute("selectedServiceId");
%>
<jsp:include page="/WEB-INF/views/common/header.jsp">
    <jsp:param name="title" value="Reports & Analytics - Smart Queue System" />
</jsp:include>

<jsp:include page="/WEB-INF/views/common/admin-navbar.jsp" />

<div class="admin-wrapper">
    <jsp:include page="/WEB-INF/views/common/admin-sidebar.jsp" />

    <main class="admin-content">
        <div class="d-flex flex-column flex-md-row justify-content-between align-items-md-center gap-3 mb-4">
            <div>
                <h3 class="fw-bold mb-1">Queue Analytics &amp; Reports</h3>
                <p class="text-muted small mb-0">Evaluate queue performance, throughput, customer wait times, and service durations</p>
            </div>
            <div>
                <a href="<%= rptContext %>/admin/reports?export=csv&startDate=<%= startDate != null ? startDate : "" %>&endDate=<%= endDate != null ? endDate : "" %>&serviceId=<%= selectedServiceId != null ? selectedServiceId : "" %>" 
                   class="btn btn-outline-success shadow-sm">
                    <i class="fa-solid fa-file-csv me-2"></i> Export to CSV
                </a>
            </div>
        </div>

        <!-- FILTER TOOLBAR -->
        <div class="card p-4 mb-4 shadow-sm">
            <form action="<%= rptContext %>/admin/reports" method="get" class="row g-3 align-items-end">
                <div class="col-md-3">
                    <label for="startDate" class="form-label small fw-semibold text-secondary">Start Date</label>
                    <input type="date" class="form-control" id="startDate" name="startDate" value="<%= startDate != null ? startDate : "" %>" required>
                </div>
                <div class="col-md-3">
                    <label for="endDate" class="form-label small fw-semibold text-secondary">End Date</label>
                    <input type="date" class="form-control" id="endDate" name="endDate" value="<%= endDate != null ? endDate : "" %>" required>
                </div>
                <div class="col-md-4">
                    <label for="serviceId" class="form-label small fw-semibold text-secondary">Filter by Service Category</label>
                    <select class="form-select" id="serviceId" name="serviceId">
                        <option value="">-- All Service Categories --</option>
                        <% if (services != null) {
                            for (ServiceEntity s : services) {
                                boolean isSel = selectedServiceId != null && selectedServiceId.intValue() == s.getServiceId();
                        %>
                            <option value="<%= s.getServiceId() %>" <%= isSel ? "selected" : "" %>>
                                <%= s.getServiceName() %> (<%= s.getServiceCode() %>)
                            </option>
                        <%  }
                           } %>
                    </select>
                </div>
                <div class="col-md-2 d-flex gap-2">
                    <button type="submit" class="btn btn-primary w-100">
                        <i class="fa-solid fa-filter me-1"></i> Apply
                    </button>
                    <a href="<%= rptContext %>/admin/reports" class="btn btn-outline-secondary">Reset</a>
                </div>
            </form>
        </div>

        <!-- SUMMARY TILES -->
        <div class="row g-3 mb-4">
            <div class="col-md-4">
                <div class="stat-card">
                    <div>
                        <div class="stat-number text-primary"><%= stats.getTotalTokensToday() %></div>
                        <div class="stat-title">Tokens Generated Today</div>
                    </div>
                    <div class="stat-icon stat-icon-blue"><i class="fa-solid fa-ticket"></i></div>
                </div>
            </div>
            <div class="col-md-4">
                <div class="stat-card">
                    <div>
                        <div class="stat-number text-success"><%= stats.getAverageServiceTimeMinutes() %> mins</div>
                        <div class="stat-title">System-wide Avg Service Duration</div>
                    </div>
                    <div class="stat-icon stat-icon-emerald"><i class="fa-solid fa-stopwatch"></i></div>
                </div>
            </div>
            <div class="col-md-4">
                <div class="stat-card">
                    <div>
                        <div class="stat-number text-dark"><%= stats.getAverageWaitTimeMinutes() %> mins</div>
                        <div class="stat-title">System-wide Avg Wait Time</div>
                    </div>
                    <div class="stat-icon stat-icon-amber"><i class="fa-solid fa-hourglass-half"></i></div>
                </div>
            </div>
        </div>

        <!-- ANALYTICAL REPORT TABLE -->
        <div class="card shadow-sm">
            <div class="card-header bg-white py-3 d-flex justify-content-between align-items-center">
                <div class="fw-bold fs-6 text-dark">
                    <i class="fa-solid fa-table text-primary me-2"></i> Daily Queue Performance Summary
                </div>
                <span class="badge bg-light text-secondary"><%= reports != null ? reports.size() : 0 %> Report Rows</span>
            </div>

            <div class="table-responsive">
                <table class="table table-custom align-middle">
                    <thead>
                        <tr>
                            <th>Date</th>
                            <th>Service Category</th>
                            <th>Total Tokens</th>
                            <th>Completed</th>
                            <th>Cancelled</th>
                            <th>Avg Customer Wait</th>
                            <th>Avg Service Duration</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% if (reports != null && !reports.isEmpty()) {
                            for (DailyReport r : reports) { %>
                                <tr>
                                    <td class="fw-semibold text-dark"><%= r.getDate() %></td>
                                    <td>
                                        <span class="fw-semibold"><%= r.getServiceName() %></span>
                                    </td>
                                    <td><span class="badge bg-light text-dark border fs-6"><%= r.getTotalTokens() %></span></td>
                                    <td><span class="text-success fw-bold"><%= r.getCompletedTokens() %></span></td>
                                    <td><span class="text-danger fw-bold"><%= r.getCancelledTokens() %></span></td>
                                    <td>
                                        <span class="text-secondary fw-semibold">
                                            <%= r.getAvgWaitTime() > 0 ? r.getAvgWaitTime() + " mins" : "0.0 mins" %>
                                        </span>
                                    </td>
                                    <td>
                                        <span class="badge bg-info-subtle text-info fw-bold">
                                            <%= r.getAvgServiceDuration() > 0 ? r.getAvgServiceDuration() + " mins" : "N/A" %>
                                        </span>
                                    </td>
                                </tr>
                        <%  }
                           } else { %>
                            <tr>
                                <td colspan="7" class="text-center py-5 text-muted">
                                    <i class="fa-solid fa-chart-simple fa-2x mb-3 text-secondary opacity-50"></i>
                                    <div class="fw-semibold">No Data Recorded for Selected Date Range</div>
                                    <div class="small">Try selecting a broader date filter above.</div>
                                </td>
                            </tr>
                        <% } %>
                    </tbody>
                </table>
            </div>
        </div>

    </main>
</div>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />
