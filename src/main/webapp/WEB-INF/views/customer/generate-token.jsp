<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.smartqueue.model.ServiceEntity" %>
<%@ page import="com.smartqueue.model.Token" %>
<%@ page import="java.util.List" %>
<%
    String genTokenContext = request.getContextPath();
    String errorMessage = (String) request.getAttribute("errorMessage");
    String infoMessage = request.getParameter("info");
    List<ServiceEntity> activeServices = (List<ServiceEntity>) request.getAttribute("activeServices");
    Token activeToken = (Token) request.getAttribute("activeToken");
    String preselectedServiceId = request.getParameter("serviceId");
    
    // Default to first service if none preselected
    if ((preselectedServiceId == null || preselectedServiceId.isEmpty()) && activeServices != null && !activeServices.isEmpty()) {
        preselectedServiceId = String.valueOf(activeServices.get(0).getServiceId());
    }
%>
<jsp:include page="/WEB-INF/views/common/header.jsp">
    <jsp:param name="title" value="Create Queue Token - Smart Queue System" />
</jsp:include>

<jsp:include page="/WEB-INF/views/common/customer-navbar.jsp" />

<div class="customer-container py-4">
    <div class="row justify-content-center">
        <div class="col-lg-8 col-md-10">

            <!-- Back navigation & Title -->
            <div class="d-flex justify-content-between align-items-center mb-3">
                <div>
                    <h3 class="fw-bold mb-1 text-dark">
                        <i class="fa-solid fa-ticket text-primary me-2"></i>Create Queue Token
                    </h3>
                    <p class="text-muted small mb-0">Select a counter below to get your live queue number and wait-time estimate.</p>
                </div>
                <div>
                    <a href="<%= genTokenContext %>/customer/dashboard" class="btn btn-outline-secondary btn-sm">
                        <i class="fa-solid fa-arrow-left me-1"></i> Dashboard
                    </a>
                </div>
            </div>

            <!-- Active Token Notice (if customer already has one) -->
            <% if (activeToken != null) { %>
                <div class="alert alert-info border-info shadow-sm p-3 mb-4 rounded-3 d-flex flex-column flex-sm-row justify-content-between align-items-sm-center gap-3">
                    <div class="d-flex align-items-center gap-3">
                        <i class="fa-solid fa-circle-info fs-3 text-primary"></i>
                        <div>
                            <div class="fw-bold">You currently hold active token #<%= activeToken.getTokenNumber() %></div>
                            <div class="small text-muted">
                                Service: <strong><%= activeToken.getServiceName() %></strong> | Position: <strong>#<%= activeToken.getQueuePosition() %></strong> (~<%= activeToken.getEstimatedWaitTimeMinutes() %> mins wait)
                            </div>
                        </div>
                    </div>
                    <div>
                        <a href="<%= genTokenContext %>/customer/token?action=track" class="btn btn-primary btn-sm text-nowrap">
                            <i class="fa-solid fa-satellite-dish me-1"></i> View Live Status
                        </a>
                    </div>
                </div>
            <% } %>

            <!-- Error / Warning Messages -->
            <% if (errorMessage != null && !errorMessage.isEmpty()) { %>
                <div class="alert alert-danger alert-dismissible fade show d-flex align-items-center mb-3" role="alert">
                    <i class="fa-solid fa-circle-exclamation fs-5 me-2"></i>
                    <div><%= errorMessage %></div>
                    <button type="button" class="btn-close ms-auto" data-bs-dismiss="alert"></button>
                </div>
            <% } %>

            <!-- MAIN TOKEN GENERATION CARD -->
            <div class="card p-4 p-md-4 shadow-sm border-0 rounded-4">
                <form action="<%= genTokenContext %>/customer/token" method="post" id="tokenGenForm">
                    <input type="hidden" name="action" value="generate">
                    <input type="hidden" name="serviceId" id="selectedServiceId" value="<%= preselectedServiceId != null ? preselectedServiceId : "1" %>">

                    <!-- Step 1: Counter Selection -->
                    <label class="form-label fw-bold text-dark mb-2">
                        <span class="badge bg-primary me-2">1</span> Choose Service Counter
                    </label>

                    <div class="row g-3 mb-3">
                        <% if (activeServices != null) {
                            for (ServiceEntity svc : activeServices) {
                                boolean isSelected = preselectedServiceId != null && preselectedServiceId.equals(String.valueOf(svc.getServiceId()));
                        %>
                            <div class="col-sm-6">
                                <div class="card p-3 h-100 service-card-btn <%= isSelected ? "border-primary bg-primary-subtle" : "border" %>" 
                                     id="card_<%= svc.getServiceId() %>" 
                                     onclick="selectService(<%= svc.getServiceId() %>, '<%= svc.getServiceName() %>', <%= svc.getEstimatedWaitTime() %>, <%= svc.getActiveWaitingCount() %>)" 
                                     style="cursor: pointer; transition: all 0.2s ease;">
                                    <div class="d-flex justify-content-between align-items-center mb-2">
                                        <span class="badge bg-primary text-white"><%= svc.getServiceCode() %></span>
                                        <span class="badge bg-warning-subtle text-warning-emphasis">
                                            <i class="fa-regular fa-clock me-1"></i>~<%= svc.getEstimatedWaitTime() %>m wait
                                        </span>
                                    </div>
                                    <h6 class="fw-bold mb-1 text-dark"><%= svc.getServiceName() %></h6>
                                    <div class="small text-muted mb-2"><%= svc.getDescription() %></div>
                                    <div class="small text-secondary pt-2 border-top d-flex justify-content-between">
                                        <span>In queue:</span>
                                        <strong class="text-primary"><%= svc.getActiveWaitingCount() %> ahead</strong>
                                    </div>
                                </div>
                            </div>
                        <%  }
                           } %>
                    </div>

                    <!-- Live Selection Summary Banner -->
                    <div class="p-3 bg-light rounded-3 border mb-3 d-flex justify-content-between align-items-center">
                        <div>
                            <span class="text-muted small">Selected Counter:</span>
                            <div class="fw-bold text-primary" id="summaryServiceName">Customer Support & Helpdesk</div>
                        </div>
                        <div class="text-end">
                            <span class="text-muted small">Estimated Waiting Time:</span>
                            <div class="fw-bold text-success fs-5" id="summaryWaitTime">~10 mins</div>
                        </div>
                    </div>

                    <!-- Step 2: Reason for Visit (Optional) -->
                    <div class="mb-4">
                        <label for="notes" class="form-label fw-bold text-dark mb-1">
                            <span class="badge bg-secondary me-2">2</span> Reason for Visit <span class="text-muted fw-normal">(Optional)</span>
                        </label>
                        <input type="text" class="form-control form-control-lg" id="notes" name="notes" 
                               placeholder="e.g. Account details, cash inquiry, new card...">
                    </div>

                    <!-- Submit Button -->
                    <button type="submit" class="btn btn-primary btn-lg w-100 py-3 shadow fw-bold fs-5 rounded-3" id="submitBtn">
                        <i class="fa-solid fa-ticket me-2"></i> Confirm &amp; Generate Token
                    </button>
                </form>
            </div>

            <!-- Simple Info Footer -->
            <div class="text-center mt-3 text-muted small">
                <i class="fa-solid fa-shield-halved text-success me-1"></i> FIFO Queue Guarantee: Tokens are served chronologically in the exact order generated.
            </div>

        </div>
    </div>
</div>

<script>
function selectService(id, name, waitMins, queueCount) {
    // Update hidden input
    document.getElementById('selectedServiceId').value = id;

    // Update visual card states
    document.querySelectorAll('.service-card-btn').forEach(function(card) {
        card.classList.remove('border-primary', 'bg-primary-subtle');
        card.classList.add('border');
    });

    var selectedCard = document.getElementById('card_' + id);
    if (selectedCard) {
        selectedCard.classList.remove('border');
        selectedCard.classList.add('border-primary', 'bg-primary-subtle');
    }

    // Update summary banner
    var nameElem = document.getElementById('summaryServiceName');
    var waitElem = document.getElementById('summaryWaitTime');
    if (nameElem) nameElem.innerText = name;
    if (waitElem) waitElem.innerText = '~' + waitMins + ' mins (' + queueCount + ' ahead)';
}

// Ensure first card is initialized properly on load
document.addEventListener('DOMContentLoaded', function() {
    var initialId = document.getElementById('selectedServiceId').value;
    var initialCard = document.getElementById('card_' + initialId);
    if (initialCard) {
        initialCard.click();
    }
});
</script>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />
