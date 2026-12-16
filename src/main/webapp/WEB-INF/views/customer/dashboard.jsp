<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.smartqueue.model.Token" %>
<%@ page import="com.smartqueue.model.ServiceEntity" %>
<%@ page import="com.smartqueue.model.User" %>
<%@ page import="java.util.List" %>
<%
    String custDashContext = request.getContextPath();
    User currentUser = (User) session.getAttribute("currentUser");
    String userName = (currentUser != null) ? currentUser.getName() : "Customer";

    Token activeToken = (Token) request.getAttribute("activeToken");
    Token currentServingToken = (Token) request.getAttribute("currentServingToken");
    List<ServiceEntity> activeServices = (List<ServiceEntity>) request.getAttribute("activeServices");
    Integer totalTokensCount = (Integer) request.getAttribute("totalTokensCount");
    if (totalTokensCount == null) totalTokensCount = 0;

    String successMessage = (String) request.getAttribute("successMessage");
    String errorMessage = (String) request.getAttribute("errorMessage");
%>
<jsp:include page="/WEB-INF/views/common/header.jsp">
    <jsp:param name="title" value="Customer Dashboard - Smart Queue System" />
</jsp:include>

<jsp:include page="/WEB-INF/views/common/customer-navbar.jsp" />

<div class="customer-container">

    <!-- Flash & Alert Messages -->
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

    <!-- Turn Alert Callout (Shows when Staff calls token) -->
    <div id="servingCalloutAlert" class="alert alert-primary border-primary shadow-sm d-none mb-4 p-4 text-center">
        <h4 class="fw-bold text-primary mb-2">
            <i class="fa-solid fa-bell fa-bounce me-2 text-warning"></i>
            It's Your Turn! Please Proceed to the Counter
        </h4>
        <p class="mb-0 text-secondary">
            Your token is now in <strong class="badge bg-primary">SERVING</strong> status. Please approach the service counter immediately.
        </p>
    </div>

    <!-- Welcome Hero Section -->
    <div class="customer-hero d-flex flex-column flex-md-row justify-content-between align-items-md-center gap-3">
        <div>
            <span class="badge bg-white text-primary mb-2 px-3 py-1 fw-bold">Customer Portal</span>
            <h1 class="mb-1">Welcome, <%= userName %>!</h1>
            <p class="mb-0 text-white-50">Manage your service tokens, track queue positions, and view wait-time estimates in real time.</p>
        </div>
        <div class="text-md-end">
            <div class="d-inline-flex align-items-center gap-2 bg-white bg-opacity-25 px-3 py-2 rounded-pill text-white small">
                <span class="live-dot" id="syncIndicatorDot"></span>
                <span id="syncIndicatorText">Live Queue Connected</span>
                <span class="text-white-50 ms-1" id="syncIndicatorTime"></span>
            </div>
        </div>
    </div>

    <!-- DISTINCT THREE QUICK-NAVIGATION CARDS (Dashboard, Create Token, History) -->
    <div class="row g-4 mb-4">
        <div class="col-md-4">
            <div class="quick-nav-card" onclick="location.href='<%= custDashContext %>/customer/token?action=generate'">
                <div>
                    <div class="quick-nav-icon quick-nav-icon-blue">
                        <i class="fa-solid fa-ticket"></i>
                    </div>
                    <div class="quick-nav-title">Create New Token</div>
                    <div class="quick-nav-desc">
                        Select an available counter and instantly generate your FIFO queue token with live wait-time estimation.
                    </div>
                </div>
                <div>
                    <a href="<%= custDashContext %>/customer/token?action=generate" class="btn btn-primary w-100">
                        <i class="fa-solid fa-plus me-1"></i> Create Token
                    </a>
                </div>
            </div>
        </div>

        <div class="col-md-4">
            <div class="quick-nav-card" onclick="location.href='<%= custDashContext %>/customer/token?action=track'">
                <div>
                    <div class="quick-nav-icon quick-nav-icon-emerald">
                        <i class="fa-solid fa-satellite-dish"></i>
                    </div>
                    <div class="quick-nav-title">Live Queue Radar</div>
                    <div class="quick-nav-desc">
                        Watch your active token status, queue position, and remaining wait-time update live every 3 seconds.
                    </div>
                </div>
                <div>
                    <a href="<%= custDashContext %>/customer/token?action=track" class="btn btn-outline-primary w-100">
                        <i class="fa-solid fa-eye me-1"></i> Open Radar
                    </a>
                </div>
            </div>
        </div>

        <div class="col-md-4">
            <div class="quick-nav-card" onclick="location.href='<%= custDashContext %>/customer/token?action=history'">
                <div>
                    <div class="quick-nav-icon quick-nav-icon-amber">
                        <i class="fa-solid fa-clock-rotate-left"></i>
                    </div>
                    <div class="quick-nav-title">Token History</div>
                    <div class="quick-nav-desc">
                        Review all your past, completed, and cancelled tokens (<%= totalTokensCount %> tokens on record).
                    </div>
                </div>
                <div>
                    <a href="<%= custDashContext %>/customer/token?action=history" class="btn btn-outline-secondary w-100">
                        <i class="fa-solid fa-list me-1"></i> View History
                    </a>
                </div>
            </div>
        </div>
    </div>

    <!-- ACTIVE TOKEN HIGHLIGHT (IF CUSTOMER HAS AN ACTIVE TOKEN) -->
    <div id="activeTokenSection" class="<%= activeToken == null ? "d-none" : "" %>">
        <% if (activeToken != null) { %>
        <div class="card token-card mb-4">
            <div class="token-card-header">
                <div class="d-flex align-items-center gap-2">
                    <i class="fa-solid fa-ticket-simple fs-4"></i>
                    <span class="fw-bold fs-5">Your Active Queue Token</span>
                    <span class="badge bg-light text-dark ms-2"><%= activeToken.getServiceName() %></span>
                </div>
                <div id="tokenStatusBadge">
                    <% if (activeToken.isServing()) { %>
                        <span class="badge-status badge-serving">
                            <i class="fa-solid fa-bullhorn"></i> SERVING NOW
                        </span>
                    <% } else { %>
                        <span class="badge-status badge-waiting">
                            <i class="fa-regular fa-clock"></i> WAITING
                        </span>
                    <% } %>
                </div>
            </div>

            <div class="card-body p-4 text-center">
                <div class="small text-muted text-uppercase fw-semibold" style="letter-spacing: 1px;">Token Number</div>
                <div class="token-number-hero" id="tokenNumberVal"><%= activeToken.getTokenNumber() %></div>

                <!-- 4 Metrics Row -->
                <div class="row g-3 my-3">
                    <div class="col-6 col-md-3">
                        <div class="metric-box">
                            <div class="metric-value text-primary" id="queuePositionVal">
                                <% if (activeToken.isServing()) { %>
                                    Counter
                                <% } else { %>
                                    #<%= activeToken.getQueuePosition() %>
                                <% } %>
                            </div>
                            <div class="metric-label">Queue Position</div>
                        </div>
                    </div>

                    <div class="col-6 col-md-3">
                        <div class="metric-box">
                            <div class="metric-value text-secondary" id="customersAheadVal">
                                <% if (activeToken.isServing()) { %>
                                    0
                                <% } else { %>
                                    <%= activeToken.getCustomersAhead() %>
                                <% } %>
                            </div>
                            <div class="metric-label">Customers Ahead</div>
                        </div>
                    </div>

                    <div class="col-6 col-md-3">
                        <div class="metric-box">
                            <div class="metric-value text-danger" id="waitTimeVal">
                                <% if (activeToken.isServing()) { %>
                                    Being Served
                                <% } else if (activeToken.getEstimatedWaitTimeMinutes() <= 1) { %>
                                    1 - 2 mins (Next)
                                <% } else { %>
                                    <%= activeToken.getEstimatedWaitTimeMinutes() %> mins
                                <% } %>
                            </div>
                            <div class="metric-label">Estimated Wait Time</div>
                        </div>
                    </div>

                    <div class="col-6 col-md-3">
                        <div class="metric-box">
                            <div class="metric-value text-dark" id="currentServingVal">
                                <%= currentServingToken != null ? currentServingToken.getTokenNumber() : "None (Idle)" %>
                            </div>
                            <div class="metric-label">Now at Counter</div>
                        </div>
                    </div>
                </div>

                <div class="alert alert-light border small text-muted text-start mt-4 mb-4">
                    <i class="fa-solid fa-circle-info text-primary me-2"></i>
                    <strong>Wait-Time Notice:</strong> Displayed wait-time is an intelligent estimate computed from completed historical durations and waiting customers ahead. It dynamically updates as staff progresses through the queue.
                </div>

                <div class="d-flex flex-wrap justify-content-center gap-3">
                    <a href="<%= custDashContext %>/customer/token?action=track" class="btn btn-primary px-4 py-2">
                        <i class="fa-solid fa-satellite-dish me-2"></i> Track Full Queue View
                    </a>

                    <form action="<%= custDashContext %>/customer/token" method="post" class="d-inline"
                          onsubmit="return confirmAction('Are you sure you want to cancel this token? You will lose your current position in the queue.');">
                        <input type="hidden" name="action" value="cancel">
                        <input type="hidden" name="tokenId" value="<%= activeToken.getTokenId() %>">
                        <button type="submit" class="btn btn-outline-danger px-4 py-2">
                            <i class="fa-solid fa-ban me-2"></i> Cancel My Token
                        </button>
                    </form>
                </div>
            </div>
        </div>
        <% } %>
    </div>

    <!-- AVAILABLE SERVICE CATEGORIES -->
    <div class="card mb-4">
        <div class="card-header bg-white py-3 d-flex justify-content-between align-items-center">
            <div class="fw-bold fs-5 text-dark">
                <i class="fa-solid fa-layer-group text-primary me-2"></i> Service Counters &amp; Current Wait-Time Estimates
            </div>
            <a href="<%= custDashContext %>/customer/token?action=generate" class="btn btn-primary btn-sm">
                <i class="fa-solid fa-plus me-1"></i> Book a Token
            </a>
        </div>
        <div class="card-body p-4">
            <div class="row g-3">
                <% if (activeServices != null && !activeServices.isEmpty()) {
                    for (ServiceEntity svc : activeServices) { %>
                    <div class="col-md-6 col-lg-3">
                        <div class="card h-100 card-hover p-3 border">
                            <div class="d-flex justify-content-between align-items-start mb-2">
                                <span class="badge bg-primary-subtle text-primary fw-bold px-2 py-1"><%= svc.getServiceCode() %></span>
                                <span class="badge <%= svc.getActiveWaitingCount() > 0 ? "bg-warning-subtle text-warning-dark" : "bg-success-subtle text-success-dark" %> small">
                                    <%= svc.getActiveWaitingCount() %> Waiting
                                </span>
                            </div>
                            <h6 class="fw-bold text-dark mb-1"><%= svc.getServiceName() %></h6>
                            <p class="small text-muted mb-2 flex-grow-1"><%= svc.getDescription() %></p>
                            
                            <div class="p-2 bg-light rounded mb-3 small d-flex justify-content-between align-items-center">
                                <span class="text-muted">Estimated Wait:</span>
                                <strong class="text-danger">~<%= svc.getEstimatedWaitTime() %> mins</strong>
                            </div>

                            <a href="<%= custDashContext %>/customer/token?action=generate&serviceId=<%= svc.getServiceId() %>" class="btn btn-outline-primary btn-sm w-100">
                                <i class="fa-solid fa-plus me-1"></i> Select Counter
                            </a>
                        </div>
                    </div>
                <%   }
                   } %>
            </div>
        </div>
    </div>

</div>

<!-- Real-time Polling Script -->
<script src="<%= custDashContext %>/static/js/customer-polling.js"></script>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />
