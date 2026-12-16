<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.smartqueue.model.DashboardStats" %>
<%@ page import="com.smartqueue.model.Token" %>
<%@ page import="com.smartqueue.model.ServiceEntity" %>
<%@ page import="java.util.List" %>
<%
    String adminDashCtx = request.getContextPath();
    DashboardStats stats = (DashboardStats) request.getAttribute("stats");
    if (stats == null) stats = new DashboardStats();

    List<Token> activeQueue = (List<Token>) request.getAttribute("activeQueue");
    List<ServiceEntity> services = (List<ServiceEntity>) request.getAttribute("services");

    String successMessage = (String) request.getAttribute("successMessage");
    String errorMessage = (String) request.getAttribute("errorMessage");
%>
<jsp:include page="/WEB-INF/views/common/header.jsp">
    <jsp:param name="title" value="Admin Operations Dashboard - Smart Queue System" />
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

        <div id="queueRefreshNotice" class="alert alert-info alert-dismissible fade show d-none mb-4" role="alert">
            <i class="fa-solid fa-arrows-rotate me-2"></i>
            Queue status updated by external counter action. <a href="javascript:location.reload()" class="fw-bold alert-link">Refresh view</a>
        </div>

        <!-- Dashboard Header -->
        <div class="d-flex flex-column flex-md-row justify-content-between align-items-md-center gap-3 mb-4">
            <div>
                <h3 class="fw-bold mb-1">Queue Operations Command Center</h3>
                <p class="text-muted small mb-0">Real-time FIFO queue monitoring, customer servicing, and wait-time metrics</p>
            </div>
            <div>
                <a href="<%= adminDashCtx %>/admin/queue" class="btn btn-primary shadow-sm">
                    <i class="fa-solid fa-list-ol me-2"></i> Manage Active Queues
                </a>
            </div>
        </div>

        <!-- STATISTIC CARDS ROW -->
        <div class="row g-3 mb-4">
            <div class="col-sm-6 col-xl-3">
                <div class="stat-card">
                    <div>
                        <div class="stat-number text-primary" id="statWaitingToday"><%= stats.getWaitingCustomersToday() %></div>
                        <div class="stat-title">Waiting Customers</div>
                    </div>
                    <div class="stat-icon stat-icon-amber">
                        <i class="fa-solid fa-user-clock"></i>
                    </div>
                </div>
            </div>

            <div class="col-sm-6 col-xl-3">
                <div class="stat-card">
                    <div>
                        <div class="stat-number text-info" id="statServingToday"><%= stats.getCurrentlyServingToday() %></div>
                        <div class="stat-title">Currently Serving</div>
                    </div>
                    <div class="stat-icon stat-icon-blue">
                        <i class="fa-solid fa-headset"></i>
                    </div>
                </div>
            </div>

            <div class="col-sm-6 col-xl-3">
                <div class="stat-card">
                    <div>
                        <div class="stat-number text-success" id="statCompletedToday"><%= stats.getCompletedTokensToday() %></div>
                        <div class="stat-title">Completed Today</div>
                    </div>
                    <div class="stat-icon stat-icon-emerald">
                        <i class="fa-solid fa-circle-check"></i>
                    </div>
                </div>
            </div>

            <div class="col-sm-6 col-xl-3">
                <div class="stat-card">
                    <div>
                        <div class="stat-number text-danger" id="statCancelledToday"><%= stats.getCancelledTokensToday() %></div>
                        <div class="stat-title">Cancelled Today</div>
                    </div>
                    <div class="stat-icon stat-icon-red">
                        <i class="fa-solid fa-ban"></i>
                    </div>
                </div>
            </div>

            <div class="col-sm-6 col-xl-3">
                <div class="stat-card">
                    <div>
                        <div class="stat-number text-dark" id="statTotalToday"><%= stats.getTotalTokensToday() %></div>
                        <div class="stat-title">Total Tokens Today</div>
                    </div>
                    <div class="stat-icon stat-icon-indigo">
                        <i class="fa-solid fa-ticket"></i>
                    </div>
                </div>
            </div>

            <div class="col-sm-6 col-xl-3">
                <div class="stat-card">
                    <div>
                        <div class="stat-number text-dark" id="statAvgServiceTime"><%= stats.getAverageServiceTimeMinutes() %>m</div>
                        <div class="stat-title">Avg Service Duration</div>
                    </div>
                    <div class="stat-icon stat-icon-blue">
                        <i class="fa-solid fa-stopwatch"></i>
                    </div>
                </div>
            </div>

            <div class="col-sm-6 col-xl-3">
                <div class="stat-card">
                    <div>
                        <div class="stat-number text-dark"><%= stats.getAverageWaitTimeMinutes() %>m</div>
                        <div class="stat-title">Avg Customer Wait</div>
                    </div>
                    <div class="stat-icon stat-icon-amber">
                        <i class="fa-solid fa-hourglass-half"></i>
                    </div>
                </div>
            </div>

            <div class="col-sm-6 col-xl-3">
                <div class="stat-card">
                    <div>
                        <div class="stat-number text-dark"><%= stats.getTotalRegisteredCustomers() %></div>
                        <div class="stat-title">Registered Customers</div>
                    </div>
                    <div class="stat-icon stat-icon-emerald">
                        <i class="fa-solid fa-users"></i>
                    </div>
                </div>
            </div>
        </div>

        <!-- QUICK CALL COUNTER ACTION BAR -->
        <div class="card p-3 mb-4 shadow-sm">
            <div class="d-flex flex-column flex-lg-row align-items-lg-center justify-content-between gap-3">
                <div class="d-flex align-items-center gap-2">
                    <span class="badge bg-primary p-2 fs-6"><i class="fa-solid fa-bullhorn"></i></span>
                    <div>
                        <h6 class="fw-bold mb-0">Call Next Waiting Customer (FIFO)</h6>
                        <small class="text-muted">Calls the earliest waiting customer for the selected service counter</small>
                    </div>
                </div>

                <form action="<%= adminDashCtx %>/admin/queue" method="post" class="d-flex gap-2">
                    <input type="hidden" name="action" value="call_next">
                    <select name="serviceId" class="form-select" required style="min-width: 250px;">
                        <option value="" disabled selected>-- Select Service Category --</option>
                        <% if (services != null) {
                            for (ServiceEntity s : services) { %>
                                <option value="<%= s.getServiceId() %>">
                                    <%= s.getServiceName() %> (<%= s.getServiceCode() %>) - [<%= s.getActiveWaitingCount() %> Waiting]
                                </option>
                        <%  }
                           } %>
                    </select>
                    <button type="submit" class="btn btn-primary text-nowrap">
                        <i class="fa-solid fa-bell me-1"></i> Call Next
                    </button>
                </form>
            </div>
        </div>

        <div class="row g-4">
            <!-- ACTIVE FIFO QUEUE TABLE -->
            <div class="col-lg-8">
                <div class="card shadow-sm h-100">
                    <div class="card-header bg-white py-3 d-flex justify-content-between align-items-center">
                        <div class="fw-bold fs-6 text-dark">
                            <i class="fa-solid fa-list-ol text-primary me-2"></i> Active Queue Stream (FIFO Order)
                        </div>
                        <span class="badge bg-light text-secondary"><%= activeQueue != null ? activeQueue.size() : 0 %> In Queue</span>
                    </div>

                    <div class="table-responsive">
                        <table class="table table-custom align-middle">
                            <thead>
                                <tr>
                                    <th>Pos</th>
                                    <th>Token #</th>
                                    <th>Customer</th>
                                    <th>Service</th>
                                    <th>Est. Wait</th>
                                    <th>Status</th>
                                    <th class="text-end">Staff Actions</th>
                                </tr>
                            </thead>
                            <tbody>
                                <% if (activeQueue != null && !activeQueue.isEmpty()) {
                                    for (Token item : activeQueue) { %>
                                        <tr>
                                            <td>
                                                <% if (item.isServing()) { %>
                                                    <span class="badge bg-primary text-white">Counter</span>
                                                <% } else { %>
                                                    <span class="badge bg-light text-dark border">#<%= item.getQueuePosition() %></span>
                                                <% } %>
                                            </td>
                                            <td>
                                                <span class="fw-bold <%= item.isServing() ? "text-primary fs-6" : "text-dark" %>"><%= item.getTokenNumber() %></span>
                                            </td>
                                            <td>
                                                <div class="fw-semibold"><%= item.getUserName() %></div>
                                                <div class="small text-muted"><%= item.getUserPhone() %></div>
                                            </td>
                                            <td>
                                                <span class="small fw-semibold"><%= item.getServiceName() %></span>
                                            </td>
                                            <td>
                                                <% if (item.isServing()) { %>
                                                    <span class="badge bg-info-subtle text-info fw-semibold">At Counter</span>
                                                <% } else { %>
                                                    <span class="text-danger fw-semibold"><%= item.getEstimatedWaitTimeMinutes() %>m</span>
                                                <% } %>
                                            </td>
                                            <td>
                                                <% if (item.isServing()) { %>
                                                    <span class="badge-status badge-serving">SERVING</span>
                                                <% } else { %>
                                                    <span class="badge-status badge-waiting">WAITING</span>
                                                <% } %>
                                            </td>
                                            <td class="text-end text-nowrap">
                                                <% if (item.isServing()) { %>
                                                    <form action="<%= adminDashCtx %>/admin/queue" method="post" class="d-inline"
                                                          onsubmit="return confirmAction('Complete service for Token <%= item.getTokenNumber() %>? Duration will be computed.');">
                                                        <input type="hidden" name="action" value="complete">
                                                        <input type="hidden" name="tokenId" value="<%= item.getTokenId() %>">
                                                        <button type="submit" class="btn btn-success btn-sm px-2 py-1" title="Mark Service Completed">
                                                            <i class="fa-solid fa-check me-1"></i> Complete
                                                        </button>
                                                    </form>
                                                <% } %>

                                                <form action="<%= adminDashCtx %>/admin/queue" method="post" class="d-inline"
                                                      onsubmit="return confirmAction('Cancel Token <%= item.getTokenNumber() %>?');">
                                                    <input type="hidden" name="action" value="cancel">
                                                    <input type="hidden" name="tokenId" value="<%= item.getTokenId() %>">
                                                    <button type="submit" class="btn btn-outline-danger btn-sm px-2 py-1 ms-1" title="Cancel Token">
                                                        <i class="fa-solid fa-xmark"></i>
                                                    </button>
                                                </form>
                                            </td>
                                        </tr>
                                <%   }
                                   } else { %>
                                    <tr>
                                        <td colspan="7" class="text-center py-5 text-muted">
                                            <i class="fa-solid fa-mug-hot fa-2x mb-3 text-secondary opacity-50"></i>
                                            <div class="fw-semibold">Queue is Currently Empty</div>
                                            <div class="small">No customers are currently waiting or being served.</div>
                                        </td>
                                    </tr>
                                <% } %>
                            </tbody>
                        </table>
                    </div>
                </div>
            </div>

            <!-- SERVICE CATEGORIES QUEUE LOAD -->
            <div class="col-lg-4">
                <div class="card shadow-sm h-100">
                    <div class="card-header bg-white py-3">
                        <div class="fw-bold fs-6 text-dark">
                            <i class="fa-solid fa-chart-pie text-primary me-2"></i> Queue Load by Service
                        </div>
                    </div>
                    <div class="card-body p-3">
                        <div class="list-group list-group-flush">
                            <% if (services != null) {
                                for (ServiceEntity svc : services) { %>
                                    <div class="list-group-item d-flex justify-content-between align-items-center px-2 py-3">
                                        <div>
                                            <div class="fw-semibold text-dark"><%= svc.getServiceName() %></div>
                                            <div class="small text-muted">Code: <%= svc.getServiceCode() %> &bull; Avg <%= svc.getCalculatedAvgServiceTime() %>m</div>
                                        </div>
                                        <div class="text-end">
                                            <span class="badge <%= svc.getActiveWaitingCount() > 0 ? "bg-primary" : "bg-secondary" %> rounded-pill px-3 py-2 fs-6">
                                                <%= svc.getActiveWaitingCount() %> Waiting
                                            </span>
                                        </div>
                                    </div>
                            <%  }
                               } %>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </main>
</div>

<!-- Admin Live Polling -->
<script src="<%= adminDashCtx %>/static/js/admin-polling.js"></script>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />
