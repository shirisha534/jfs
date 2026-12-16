<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.smartqueue.model.Token" %>
<%@ page import="java.util.List" %>
<%
    String histContext = request.getContextPath();
    List<Token> tokenHistory = (List<Token>) request.getAttribute("tokenHistory");
    Integer completedCount = (Integer) request.getAttribute("completedCount");
    Integer cancelledCount = (Integer) request.getAttribute("cancelledCount");
    Integer waitingCount = (Integer) request.getAttribute("waitingCount");
    if (completedCount == null) completedCount = 0;
    if (cancelledCount == null) cancelledCount = 0;
    if (waitingCount == null) waitingCount = 0;
    int totalCount = tokenHistory != null ? tokenHistory.size() : 0;
%>
<jsp:include page="/WEB-INF/views/common/header.jsp">
    <jsp:param name="title" value="My Token History - Smart Queue System" />
</jsp:include>

<jsp:include page="/WEB-INF/views/common/customer-navbar.jsp" />

<div class="customer-container">
    <!-- Header Navigation -->
    <div class="d-flex flex-column flex-md-row justify-content-between align-items-md-center gap-3 mb-4">
        <div>
            <div class="d-flex align-items-center gap-2 mb-1">
                <a href="<%= histContext %>/customer/dashboard" class="btn btn-outline-secondary btn-sm">
                    <i class="fa-solid fa-arrow-left me-1"></i> Dashboard
                </a>
                <span class="text-muted">/</span>
                <span class="fw-semibold text-primary">Token History</span>
            </div>
            <h2 class="fw-bold mb-0">My Token &amp; Service History</h2>
        </div>
        <div class="d-flex gap-2">
            <a href="<%= histContext %>/customer/token?action=generate" class="btn btn-primary btn-sm">
                <i class="fa-solid fa-plus me-1"></i> Create New Token
            </a>
            <a href="<%= histContext %>/customer/token?action=track" class="btn btn-outline-primary btn-sm">
                <i class="fa-solid fa-satellite-dish me-1"></i> Live Radar
            </a>
        </div>
    </div>

    <!-- SUMMARY TILES ROW -->
    <div class="row g-3 mb-4">
        <div class="col-sm-6 col-md-3">
            <div class="card p-3 shadow-sm border">
                <div class="d-flex justify-content-between align-items-center">
                    <div>
                        <div class="fs-4 fw-bold text-dark"><%= totalCount %></div>
                        <div class="small text-muted text-uppercase fw-semibold">Total Tokens</div>
                    </div>
                    <div class="quick-nav-icon quick-nav-icon-indigo m-0" style="width: 44px; height: 44px;">
                        <i class="fa-solid fa-ticket"></i>
                    </div>
                </div>
            </div>
        </div>

        <div class="col-sm-6 col-md-3">
            <div class="card p-3 shadow-sm border">
                <div class="d-flex justify-content-between align-items-center">
                    <div>
                        <div class="fs-4 fw-bold text-success"><%= completedCount %></div>
                        <div class="small text-muted text-uppercase fw-semibold">Completed</div>
                    </div>
                    <div class="quick-nav-icon quick-nav-icon-emerald m-0" style="width: 44px; height: 44px;">
                        <i class="fa-solid fa-circle-check"></i>
                    </div>
                </div>
            </div>
        </div>

        <div class="col-sm-6 col-md-3">
            <div class="card p-3 shadow-sm border">
                <div class="d-flex justify-content-between align-items-center">
                    <div>
                        <div class="fs-4 fw-bold text-primary"><%= waitingCount %></div>
                        <div class="small text-muted text-uppercase fw-semibold">Active in Queue</div>
                    </div>
                    <div class="quick-nav-icon quick-nav-icon-blue m-0" style="width: 44px; height: 44px;">
                        <i class="fa-solid fa-clock"></i>
                    </div>
                </div>
            </div>
        </div>

        <div class="col-sm-6 col-md-3">
            <div class="card p-3 shadow-sm border">
                <div class="d-flex justify-content-between align-items-center">
                    <div>
                        <div class="fs-4 fw-bold text-danger"><%= cancelledCount %></div>
                        <div class="small text-muted text-uppercase fw-semibold">Cancelled</div>
                    </div>
                    <div class="quick-nav-icon m-0" style="width: 44px; height: 44px; background: #fee2e2; color: #dc2626;">
                        <i class="fa-solid fa-ban"></i>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <!-- FILTER BUTTONS BAR -->
    <div class="card p-3 mb-4 shadow-sm">
        <div class="d-flex flex-wrap align-items-center justify-content-between gap-2">
            <div class="d-flex align-items-center gap-2">
                <span class="small fw-bold text-muted text-uppercase me-1"><i class="fa-solid fa-filter me-1"></i> Filter:</span>
                <button type="button" class="btn btn-sm btn-primary filter-btn active" onclick="filterHistory('ALL', this)">All (<%= totalCount %>)</button>
                <button type="button" class="btn btn-sm btn-outline-secondary filter-btn" onclick="filterHistory('COMPLETED', this)">Completed (<%= completedCount %>)</button>
                <button type="button" class="btn btn-sm btn-outline-secondary filter-btn" onclick="filterHistory('WAITING', this)">Waiting (<%= waitingCount %>)</button>
                <button type="button" class="btn btn-sm btn-outline-secondary filter-btn" onclick="filterHistory('CANCELLED', this)">Cancelled (<%= cancelledCount %>)</button>
            </div>
            <div class="small text-muted">
                Displaying <strong><%= totalCount %></strong> total token records
            </div>
        </div>
    </div>

    <!-- TOKEN HISTORY TABLE -->
    <div class="card shadow-sm border">
        <div class="table-responsive">
            <table class="table table-custom align-middle" id="historyTable">
                <thead>
                    <tr>
                        <th>Token #</th>
                        <th>Service Counter</th>
                        <th>Date</th>
                        <th>Registered At</th>
                        <th>Started At</th>
                        <th>Completed At</th>
                        <th>Status</th>
                        <th>Notes / Reason</th>
                    </tr>
                </thead>
                <tbody>
                    <% if (tokenHistory != null && !tokenHistory.isEmpty()) {
                        for (Token t : tokenHistory) { 
                            String rowStatus = t.getStatus().toUpperCase();
                    %>
                            <tr class="history-row" data-status="<%= rowStatus %>">
                                <td>
                                    <span class="fw-bold text-primary fs-6"><%= t.getTokenNumber() %></span>
                                </td>
                                <td>
                                    <div class="fw-semibold text-dark"><%= t.getServiceName() %></div>
                                    <span class="badge bg-light text-muted"><%= t.getServiceCode() %></span>
                                </td>
                                <td><%= t.getTokenDate() %></td>
                                <td class="small text-muted"><%= t.getCreatedAt() %></td>
                                <td class="small text-muted"><%= t.getStartTime() != null ? t.getStartTime() : "-" %></td>
                                <td class="small text-muted"><%= t.getCompletedAt() != null ? t.getCompletedAt() : "-" %></td>
                                <td>
                                    <% if (t.isWaiting()) { %>
                                        <span class="badge-status badge-waiting">WAITING</span>
                                    <% } else if (t.isServing()) { %>
                                        <span class="badge-status badge-serving">SERVING</span>
                                    <% } else if (t.isCompleted()) { %>
                                        <span class="badge-status badge-completed">COMPLETED</span>
                                    <% } else if (t.isCancelled()) { %>
                                        <span class="badge-status badge-cancelled">CANCELLED</span>
                                    <% } %>
                                </td>
                                <td class="small text-muted"><%= (t.getNotes() != null && !t.getNotes().isEmpty()) ? t.getNotes() : "-" %></td>
                            </tr>
                    <%  }
                       } else { %>
                        <tr>
                            <td colspan="8" class="text-center py-5 text-muted">
                                <i class="fa-solid fa-receipt fa-3x mb-3 text-secondary opacity-50"></i>
                                <div class="fw-bold fs-5">No Token History Found</div>
                                <div class="small mb-3">You have not generated any tokens yet.</div>
                                <a href="<%= histContext %>/customer/token?action=generate" class="btn btn-primary btn-sm">
                                    <i class="fa-solid fa-plus me-1"></i> Create Your First Token
                                </a>
                            </td>
                        </tr>
                    <% } %>
                </tbody>
            </table>
        </div>
    </div>
</div>

<script>
    function filterHistory(status, btn) {
        document.querySelectorAll('.filter-btn').forEach(function(b) {
            b.classList.remove('btn-primary', 'active');
            b.classList.add('btn-outline-secondary');
        });
        btn.classList.remove('btn-outline-secondary');
        btn.classList.add('btn-primary', 'active');

        var rows = document.querySelectorAll('.history-row');
        rows.forEach(function(row) {
            var rowStatus = row.getAttribute('data-status');
            if (status === 'ALL') {
                row.style.display = '';
            } else if (status === 'WAITING' && (rowStatus === 'WAITING' || rowStatus === 'SERVING')) {
                row.style.display = '';
            } else if (rowStatus === status) {
                row.style.display = '';
            } else {
                row.style.display = 'none';
            }
        });
    }
</script>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />
