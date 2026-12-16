<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.smartqueue.model.Token" %>
<%
    String trackContext = request.getContextPath();
    Token activeToken = (Token) request.getAttribute("activeToken");
    Token currentServingToken = (Token) request.getAttribute("currentServingToken");

    String newlyCreated = request.getParameter("newlyCreated");
    String infoParam = request.getParameter("info");
    String paramTokenNum = request.getParameter("tokenNum");
    String paramPos = request.getParameter("pos");
    String paramWait = request.getParameter("wait");
    String paramService = request.getParameter("serviceName");
%>
<jsp:include page="/WEB-INF/views/common/header.jsp">
    <jsp:param name="title" value="Live Queue Radar - Smart Queue System" />
</jsp:include>

<jsp:include page="/WEB-INF/views/common/customer-navbar.jsp" />

<div class="customer-container">
    <div class="d-flex flex-column flex-md-row justify-content-between align-items-md-center gap-3 mb-4">
        <div>
            <div class="d-flex align-items-center gap-2 mb-1">
                <a href="<%= trackContext %>/customer/dashboard" class="btn btn-outline-secondary btn-sm">
                    <i class="fa-solid fa-arrow-left me-1"></i> Dashboard
                </a>
                <span class="text-muted">/</span>
                <span class="fw-semibold text-primary">Live Radar</span>
            </div>
            <h2 class="fw-bold mb-0">Live Queue Radar &amp; Wait-Time Tracker</h2>
        </div>
        <div class="d-flex align-items-center gap-2">
            <div class="d-inline-flex align-items-center gap-2 bg-white px-3 py-2 rounded-pill shadow-sm border small">
                <span class="live-dot" id="syncIndicatorDot"></span>
                <span id="syncIndicatorText" class="fw-bold text-success">Live Radar Active</span>
            </div>
            <a href="<%= trackContext %>/customer/token?action=history" class="btn btn-outline-secondary btn-sm">
                <i class="fa-solid fa-clock-rotate-left me-1"></i> Token History
            </a>
        </div>
    </div>

    <!-- ACTIVE TOKEN NOTICE -->
    <% if ("already_active".equals(infoParam)) { %>
        <div class="alert alert-info border-info shadow-sm p-3 mb-4 rounded-3 d-flex align-items-center gap-3">
            <i class="fa-solid fa-circle-info fs-3 text-primary"></i>
            <div>
                <strong class="text-primary">You already hold an active token in the queue!</strong>
                <div class="small text-muted">Here is your live tracking radar and position. If you wish to take another service, please cancel this token first.</div>
            </div>
        </div>
    <% } %>

    <!-- NEWLY CREATED TOKEN CELEBRATION BANNER -->
    <% if ("true".equals(newlyCreated) && paramTokenNum != null) { %>
        <div class="alert alert-success border-success shadow-sm p-4 mb-4">
            <div class="d-flex align-items-start gap-3">
                <i class="fa-solid fa-circle-check fs-1 text-success mt-1"></i>
                <div class="flex-grow-1">
                    <h4 class="fw-bold text-success mb-1">🎉 Token <%= paramTokenNum %> Generated Successfully!</h4>
                    <p class="mb-2 text-dark">
                        Your token has been entered into the live queue for <strong><%= paramService != null ? paramService : "your selected service" %></strong>.
                    </p>
                    <div class="d-flex flex-wrap gap-2">
                        <span class="badge bg-primary fs-6 px-3 py-2">Queue Position: #<%= paramPos != null ? paramPos : "1" %></span>
                        <span class="badge bg-danger fs-6 px-3 py-2">Estimated Wait: <%= paramWait != null ? paramWait : "10" %> mins</span>
                    </div>
                </div>
            </div>
        </div>
    <% } %>

    <!-- Turn Alert Callout -->
    <div id="servingCalloutAlert" class="alert alert-primary border-primary shadow-sm d-none mb-4 p-4 text-center">
        <h4 class="fw-bold text-primary mb-2">
            <i class="fa-solid fa-bell fa-bounce me-2 text-warning"></i>
            It's Your Turn! Please Proceed to the Counter
        </h4>
        <p class="mb-0 text-secondary">
            Your token is now in <strong class="badge bg-primary">SERVING</strong> status. Please approach the service counter immediately.
        </p>
    </div>

    <% if (activeToken != null) { %>
        <div id="activeTokenSection" class="card shadow-sm border-0 mb-4 overflow-hidden">
            <div class="bg-primary text-white p-4 d-flex flex-column flex-md-row justify-content-between align-items-md-center gap-3">
                <div>
                    <span class="badge bg-white text-primary px-3 py-1 fw-bold fs-6"><%= activeToken.getServiceName() %></span>
                    <div class="small text-white-50 mt-1">Generated: <%= activeToken.getCreatedAt() %></div>
                </div>
                <div id="tokenStatusBadge">
                    <% if (activeToken.isServing()) { %>
                        <span class="badge-status badge-serving bg-white text-primary">
                            <i class="fa-solid fa-bullhorn"></i> SERVING NOW
                        </span>
                    <% } else { %>
                        <span class="badge-status badge-waiting bg-warning text-dark">
                            <i class="fa-regular fa-clock"></i> WAITING
                        </span>
                    <% } %>
                </div>
            </div>

            <div class="card-body p-4 p-md-5 text-center">
                <div class="small text-muted text-uppercase fw-bold" style="letter-spacing: 2px;">Your Token Number</div>
                <div class="token-number-hero my-2" id="tokenNumberVal"><%= activeToken.getTokenNumber() %></div>

                <div class="row g-3 justify-content-center my-4">
                    <div class="col-6 col-md-3">
                        <div class="metric-box bg-white shadow-sm border">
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
                        <div class="metric-box bg-white shadow-sm border">
                            <div class="metric-value text-secondary" id="customersAheadVal">
                                <% if (activeToken.isServing()) { %>
                                    0
                                <% } else { %>
                                    <%= activeToken.getCustomersAhead() %>
                                <% } %>
                            </div>
                            <div class="metric-label">Waiting Ahead</div>
                        </div>
                    </div>

                    <div class="col-6 col-md-3">
                        <div class="metric-box bg-white shadow-sm border">
                            <div class="metric-value text-danger" id="waitTimeVal">
                                <% if (activeToken.isServing()) { %>
                                    Being Served
                                <% } else if (activeToken.getEstimatedWaitTimeMinutes() <= 1) { %>
                                    1 - 2 mins (Next)
                                <% } else { %>
                                    <%= activeToken.getEstimatedWaitTimeMinutes() %> mins
                                <% } %>
                            </div>
                            <div class="metric-label">Estimated Wait</div>
                        </div>
                    </div>

                    <div class="col-6 col-md-3">
                        <div class="metric-box bg-white shadow-sm border">
                            <div class="metric-value text-dark" id="currentServingVal">
                                <%= currentServingToken != null ? currentServingToken.getTokenNumber() : "None (Idle)" %>
                            </div>
                            <div class="metric-label">Currently at Counter</div>
                        </div>
                    </div>
                </div>

                <div class="alert alert-info border-info text-start d-flex align-items-start gap-2 mb-4">
                    <i class="fa-solid fa-circle-info fs-5 mt-1 text-primary"></i>
                    <div class="small">
                        <strong>How is your wait-time calculated?</strong><br>
                        Our queue algorithm utilizes the formula: 
                        <code>Estimated Wait = (Remaining time of serving customer) + (Waiting customers ahead &times; Average service duration)</code>. 
                        The system continuously updates with every service completed by the counter staff.
                    </div>
                </div>

                <div class="d-flex flex-wrap justify-content-center gap-3">
                    <a href="<%= trackContext %>/customer/dashboard" class="btn btn-outline-secondary px-4">
                        <i class="fa-solid fa-house me-1"></i> Dashboard
                    </a>
                    <a href="<%= trackContext %>/customer/token?action=history" class="btn btn-outline-primary px-4">
                        <i class="fa-solid fa-clock-rotate-left me-1"></i> View Token History
                    </a>

                    <form action="<%= trackContext %>/customer/token" method="post" class="d-inline"
                          onsubmit="return confirmAction('Are you sure you want to cancel this token? You will lose your position in the queue.');">
                        <input type="hidden" name="action" value="cancel">
                        <input type="hidden" name="tokenId" value="<%= activeToken.getTokenId() %>">
                        <button type="submit" class="btn btn-danger px-4">
                            <i class="fa-solid fa-ban me-1"></i> Cancel Token
                        </button>
                    </form>
                </div>
            </div>
        </div>
    <% } else { %>
        <div id="noTokenSection" class="card p-5 text-center shadow-sm">
            <i class="fa-solid fa-ticket-simple fa-4x text-muted mb-3 opacity-50"></i>
            <h4 class="fw-bold">No Active Token to Track</h4>
            <p class="text-muted mb-4 mx-auto" style="max-width: 480px;">
                You currently do not have any active token waiting in the queue. You can generate a new token right now to reserve your spot.
            </p>
            <div class="d-flex justify-content-center gap-3">
                <a href="<%= trackContext %>/customer/token?action=generate" class="btn btn-primary px-4 py-2">
                    <i class="fa-solid fa-plus me-1"></i> Create a New Token
                </a>
                <a href="<%= trackContext %>/customer/token?action=history" class="btn btn-outline-secondary px-4 py-2">
                    <i class="fa-solid fa-clock-rotate-left me-1"></i> View Token History
                </a>
            </div>
        </div>
    <% } %>
</div>

<!-- Real-time Polling Script -->
<script src="<%= trackContext %>/static/js/customer-polling.js"></script>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />
