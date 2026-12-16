<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.smartqueue.model.Token" %>
<%@ page import="com.smartqueue.model.ServiceEntity" %>
<%@ page import="java.util.List" %>
<%
    String qmContext = request.getContextPath();
    List<Token> activeQueue = (List<Token>) request.getAttribute("activeQueue");
    List<Token> allTodayTokens = (List<Token>) request.getAttribute("allTodayTokens");
    Token currentServing = (Token) request.getAttribute("currentServing");
    List<ServiceEntity> services = (List<ServiceEntity>) request.getAttribute("services");
    Integer selectedServiceId = (Integer) request.getAttribute("selectedServiceId");

    String successMessage = (String) request.getAttribute("successMessage");
    String errorMessage = (String) request.getAttribute("errorMessage");
    String warningMessage = (String) request.getAttribute("warningMessage");
%>
<jsp:include page="/WEB-INF/views/common/header.jsp">
    <jsp:param name="title" value="Queue Management - Smart Queue System" />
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

        <% if (warningMessage != null && !warningMessage.isEmpty()) { %>
            <div class="alert alert-warning alert-dismissible fade show d-flex align-items-center mb-4" role="alert">
                <i class="fa-solid fa-circle-exclamation fs-5 me-2"></i>
                <div><%= warningMessage %></div>
                <button type="button" class="btn-close ms-auto" data-bs-dismiss="alert"></button>
            </div>
        <% } %>

        <!-- Page Header -->
        <div class="d-flex flex-column flex-md-row justify-content-between align-items-md-center gap-3 mb-4">
            <div>
                <h3 class="fw-bold mb-1">Queue Management Console</h3>
                <p class="text-muted small mb-0">First-In First-Out (FIFO) queue processing, calling, servicing, and cancellations</p>
            </div>
        </div>

        <!-- SERVICE FILTER & CALL NEXT ACTION CARD -->
        <div class="card p-4 mb-4 shadow-sm">
            <div class="row g-3 align-items-end">
                <div class="col-md-5">
                    <form action="<%= qmContext %>/admin/queue" method="get" id="filterForm">
                        <label for="filterServiceId" class="form-label fw-bold text-dark small">Filter by Service Category</label>
                        <select name="serviceId" id="filterServiceId" class="form-select" onchange="document.getElementById('filterForm').submit()">
                            <option value="">-- All Active Categories --</option>
                            <% if (services != null) {
                                for (ServiceEntity svc : services) {
                                    boolean isSel = selectedServiceId != null && selectedServiceId.intValue() == svc.getServiceId();
                            %>
                                <option value="<%= svc.getServiceId() %>" <%= isSel ? "selected" : "" %>>
                                    <%= svc.getServiceName() %> (<%= svc.getServiceCode() %>)
                                </option>
                            <%  }
                               } %>
                        </select>
                    </form>
                </div>

                <div class="col-md-7 text-md-end">
                    <form action="<%= qmContext %>/admin/queue" method="post" class="d-inline">
                        <input type="hidden" name="action" value="call_next">
                        <% if (selectedServiceId != null) { %>
                            <input type="hidden" name="serviceId" value="<%= selectedServiceId %>">
                            <button type="submit" class="btn btn-primary btn-lg shadow-sm">
                                <i class="fa-solid fa-bullhorn me-2"></i> Call Next Waiting Token (FIFO)
                            </button>
                        <% } else { %>
                            <button type="button" class="btn btn-primary btn-lg shadow-sm" data-bs-toggle="modal" data-bs-target="#callNextModal">
                                <i class="fa-solid fa-bullhorn me-2"></i> Call Next Token (FIFO)
                            </button>
                        <% } %>
                    </form>
                </div>
            </div>
        </div>

        <!-- CURRENT SERVING COUNTER BANNER (IF FILTERED) -->
        <% if (currentServing != null) { %>
            <div class="alert alert-primary border-primary shadow-sm mb-4 p-4">
                <div class="d-flex flex-column flex-md-row justify-content-between align-items-md-center gap-3">
                    <div class="d-flex align-items-center gap-3">
                        <div class="badge bg-primary fs-3 p-3 rounded-circle">
                            <i class="fa-solid fa-headset"></i>
                        </div>
                        <div>
                            <span class="badge bg-primary text-white text-uppercase px-2 py-1 mb-1">Serving at Counter Now</span>
                            <h2 class="fw-bold text-primary mb-0"><%= currentServing.getTokenNumber() %></h2>
                            <div class="text-secondary small">
                                Customer: <strong><%= currentServing.getUserName() %></strong> &bull; Started At: <%= currentServing.getStartTime() %>
                            </div>
                        </div>
                    </div>
                    <div>
                        <form action="<%= qmContext %>/admin/queue" method="post" class="d-inline"
                              onsubmit="return confirmAction('Mark Token <%= currentServing.getTokenNumber() %> as completed?');">
                            <input type="hidden" name="action" value="complete">
                            <input type="hidden" name="tokenId" value="<%= currentServing.getTokenId() %>">
                            <% if (selectedServiceId != null) { %>
                                <input type="hidden" name="serviceId" value="<%= selectedServiceId %>">
                            <% } %>
                            <button type="submit" class="btn btn-success btn-lg px-4 shadow-sm">
                                <i class="fa-solid fa-check me-2"></i> Complete Service
                            </button>
                        </form>
                    </div>
                </div>
            </div>
        <% } %>

        <!-- ACTIVE WAITING QUEUE TABLE -->
        <div class="card shadow-sm mb-4">
            <div class="card-header bg-white py-3 d-flex justify-content-between align-items-center">
                <div class="fw-bold fs-6 text-dark">
                    <i class="fa-solid fa-clock text-primary me-2"></i> Live FIFO Queue Stream
                </div>
                <span class="badge bg-light text-secondary"><%= activeQueue != null ? activeQueue.size() : 0 %> Tokens Active</span>
            </div>

            <div class="table-responsive">
                <table class="table table-custom align-middle">
                    <thead>
                        <tr>
                            <th>Queue Pos</th>
                            <th>Token #</th>
                            <th>Customer Name</th>
                            <th>Service Category</th>
                            <th>Registration Time</th>
                            <th>Est. Wait Time</th>
                            <th>Status</th>
                            <th class="text-end">Actions</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% if (activeQueue != null && !activeQueue.isEmpty()) {
                            for (Token item : activeQueue) { %>
                                <tr class="<%= item.isServing() ? "table-primary bg-opacity-25" : "" %>">
                                    <td>
                                        <% if (item.isServing()) { %>
                                            <span class="badge bg-primary text-white">Serving</span>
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
                                        <span class="badge bg-light text-dark"><%= item.getServiceName() %></span>
                                    </td>
                                    <td class="small text-muted"><%= item.getCreatedAt() %></td>
                                    <td>
                                        <% if (item.isServing()) { %>
                                            <span class="badge bg-info-subtle text-info fw-semibold">At Counter</span>
                                        <% } else { %>
                                            <span class="text-danger fw-semibold"><%= item.getEstimatedWaitTimeMinutes() %> mins</span>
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
                                            <form action="<%= qmContext %>/admin/queue" method="post" class="d-inline"
                                                  onsubmit="return confirmAction('Complete service for Token <%= item.getTokenNumber() %>?');">
                                                <input type="hidden" name="action" value="complete">
                                                <input type="hidden" name="tokenId" value="<%= item.getTokenId() %>">
                                                <% if (selectedServiceId != null) { %>
                                                    <input type="hidden" name="serviceId" value="<%= selectedServiceId %>">
                                                <% } %>
                                                <button type="submit" class="btn btn-success btn-sm px-3" title="Complete Service">
                                                    <i class="fa-solid fa-check me-1"></i> Complete
                                                </button>
                                            </form>
                                        <% } %>

                                        <form action="<%= qmContext %>/admin/queue" method="post" class="d-inline"
                                              onsubmit="return confirmAction('Are you sure you want to cancel Token <%= item.getTokenNumber() %>?');">
                                            <input type="hidden" name="action" value="cancel">
                                            <input type="hidden" name="tokenId" value="<%= item.getTokenId() %>">
                                            <% if (selectedServiceId != null) { %>
                                                <input type="hidden" name="serviceId" value="<%= selectedServiceId %>">
                                            <% } %>
                                            <button type="submit" class="btn btn-outline-danger btn-sm px-2 ms-1" title="Cancel Token">
                                                <i class="fa-solid fa-xmark"></i>
                                            </button>
                                        </form>
                                    </td>
                                </tr>
                        <%   }
                           } else { %>
                            <tr>
                                <td colspan="8" class="text-center py-5 text-muted">
                                    <i class="fa-solid fa-inbox fa-2x mb-3 text-secondary opacity-50"></i>
                                    <div class="fw-semibold">No Active Tokens in Queue</div>
                                    <div class="small">The queue for this selection is currently clear.</div>
                                </td>
                            </tr>
                        <% } %>
                    </tbody>
                </table>
            </div>
        </div>

        <!-- TODAY'S COMPLETE ACTIVITY LOG (COMPLETED & CANCELLED) -->
        <div class="card shadow-sm">
            <div class="card-header bg-white py-3 d-flex justify-content-between align-items-center">
                <div class="fw-bold fs-6 text-dark">
                    <i class="fa-solid fa-history text-secondary me-2"></i> Today's Full Activity Stream
                </div>
                <span class="badge bg-light text-secondary"><%= allTodayTokens != null ? allTodayTokens.size() : 0 %> Total Logged</span>
            </div>

            <div class="table-responsive">
                <table class="table table-custom align-middle small">
                    <thead>
                        <tr>
                            <th>Token #</th>
                            <th>Customer</th>
                            <th>Service</th>
                            <th>Registered</th>
                            <th>Started</th>
                            <th>Completed</th>
                            <th>Status</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% if (allTodayTokens != null && !allTodayTokens.isEmpty()) {
                            for (Token t : allTodayTokens) { %>
                                <tr>
                                    <td>
                                        <span class="fw-bold text-primary"><%= t.getTokenNumber() %></span>
                                    </td>
                                    <td><%= t.getUserName() %></td>
                                    <td><%= t.getServiceName() %></td>
                                    <td class="text-muted"><%= t.getCreatedAt() %></td>
                                    <td class="text-muted"><%= t.getStartTime() != null ? t.getStartTime() : "-" %></td>
                                    <td class="text-muted"><%= t.getCompletedAt() != null ? t.getCompletedAt() : "-" %></td>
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
                                </tr>
                        <%   }
                           } else { %>
                            <tr>
                                <td colspan="7" class="text-center py-4 text-muted">
                                    No activity recorded today yet.
                                </td>
                            </tr>
                        <% } %>
                    </tbody>
                </table>
            </div>
        </div>

    </main>
</div>

<!-- Modal: Call Next (When All Services View is active) -->
<div class="modal fade" id="callNextModal" tabindex="-1">
    <div class="modal-dialog">
        <div class="modal-content">
            <form action="<%= qmContext %>/admin/queue" method="post">
                <input type="hidden" name="action" value="call_next">
                <div class="modal-header">
                    <h5 class="modal-title fw-bold">Select Service Counter to Call Next</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                </div>
                <div class="modal-body">
                    <div class="mb-3">
                        <label for="modalServiceId" class="form-label small fw-semibold">Service Category</label>
                        <select name="serviceId" id="modalServiceId" class="form-select" required>
                            <option value="" disabled selected>-- Select Service --</option>
                            <% if (services != null) {
                                for (ServiceEntity svc : services) { %>
                                    <option value="<%= svc.getServiceId() %>"><%= svc.getServiceName() %> (<%= svc.getServiceCode() %>)</option>
                            <%  }
                               } %>
                        </select>
                    </div>
                    <div class="small text-muted">
                        <i class="fa-solid fa-circle-info text-primary me-1"></i>
                        The earliest waiting customer for this service will be called to the counter in strict FIFO order.
                    </div>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cancel</button>
                    <button type="submit" class="btn btn-primary">Call Next Customer</button>
                </div>
            </form>
        </div>
    </div>
</div>

<script>
    window.CURRENT_SERVICE_ID = "<%= selectedServiceId != null ? selectedServiceId : "" %>";
</script>
<script src="<%= qmContext %>/static/js/admin-polling.js"></script>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />
