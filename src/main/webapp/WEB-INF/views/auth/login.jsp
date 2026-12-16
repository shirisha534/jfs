<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    String loginContext = request.getContextPath();
    String errorMessage = (String) request.getAttribute("errorMessage");
    String enteredEmail = (String) request.getAttribute("enteredEmail");
    String registeredParam = request.getParameter("registered");
    String logoutParam = request.getParameter("logout");
    String errorParam = request.getParameter("error");

    Boolean dbConnected = (Boolean) request.getAttribute("dbConnected");
    if (dbConnected == null) {
        dbConnected = com.smartqueue.util.DatabaseConnection.testConnection();
    }
    String dbError = com.smartqueue.util.DatabaseConnection.getLastError();
%>
<jsp:include page="/WEB-INF/views/common/header.jsp">
    <jsp:param name="title" value="Login - Smart Queue and Wait-Time Estimator" />
</jsp:include>

<div class="auth-wrapper">
    <div class="auth-card card">
        <div class="auth-header">
            <div class="auth-logo-icon">
                <i class="fa-solid fa-users-line"></i>
            </div>
            <h3 class="fw-bold mb-1">Smart Queue System</h3>
            <p class="text-muted small mb-0">Intelligent Wait-Time Estimation &amp; Queue Management</p>
        </div>

        <div class="auth-body">
            <!-- Database Status Indicator -->
            <% if (dbConnected != null && dbConnected) { %>
                <div class="mb-3 text-center">
                    <span class="badge bg-success-subtle text-success border border-success-subtle px-3 py-1 small">
                        <i class="fa-solid fa-database text-success me-1"></i> Database Connected (<span class="fw-bold">smart_queue_db</span>)
                    </span>
                </div>
            <% } else { %>
                <div class="alert alert-danger p-2 small mb-3 text-start">
                    <div class="d-flex align-items-center mb-1">
                        <i class="fa-solid fa-triangle-exclamation text-danger fs-5 me-2"></i>
                        <strong class="text-danger">MySQL Connection Offline</strong>
                    </div>
                    <div class="text-muted" style="font-size: 0.78rem;">
                        <%= (dbError != null && !dbError.isEmpty()) ? dbError : "Unable to reach MySQL on 127.0.0.1:3306. Please ensure MySQL Server service is running in Windows Services." %>
                    </div>
                </div>
            <% } %>

            <!-- Flash & Error Messages -->
            <% if (errorMessage != null && !errorMessage.isEmpty()) { %>
                <div class="alert alert-danger alert-dismissible fade show d-flex align-items-center small" role="alert">
                    <i class="fa-solid fa-circle-exclamation me-2 fs-5"></i>
                    <div><%= errorMessage %></div>
                    <button type="button" class="btn-close ms-auto" data-bs-dismiss="alert"></button>
                </div>
            <% } %>

            <% if ("success".equals(registeredParam)) { %>
                <div class="alert alert-success alert-dismissible fade show d-flex align-items-center small" role="alert">
                    <i class="fa-solid fa-circle-check me-2"></i>
                    <div>Registration successful! You may now sign in to access your dashboard.</div>
                    <button type="button" class="btn-close ms-auto" data-bs-dismiss="alert"></button>
                </div>
            <% } %>

            <% if ("success".equals(logoutParam)) { %>
                <div class="alert alert-info alert-dismissible fade show d-flex align-items-center small" role="alert">
                    <i class="fa-solid fa-circle-info me-2"></i>
                    <div>You have been safely logged out.</div>
                    <button type="button" class="btn-close ms-auto" data-bs-dismiss="alert"></button>
                </div>
            <% } %>

            <% if ("auth_required".equals(errorParam)) { %>
                <div class="alert alert-warning alert-dismissible fade show d-flex align-items-center small" role="alert">
                    <i class="fa-solid fa-lock me-2"></i>
                    <div>Session expired or login required. Please authenticate to proceed.</div>
                    <button type="button" class="btn-close ms-auto" data-bs-dismiss="alert"></button>
                </div>
            <% } %>

            <form action="<%= loginContext %>/login" method="post" id="loginForm">
                <div class="mb-3">
                    <label for="email" class="form-label small fw-semibold text-secondary">Email Address or Username</label>
                    <div class="input-group">
                        <span class="input-group-text bg-light text-muted"><i class="fa-regular fa-user"></i></span>
                        <input type="text" class="form-control" id="email" name="email" 
                               value="<%= enteredEmail != null ? enteredEmail : "" %>" 
                               placeholder="e.g. admin or admin@smartqueue.com" required autofocus>
                    </div>
                </div>

                <div class="mb-3">
                    <div class="d-flex justify-content-between align-items-center">
                        <label for="password" class="form-label small fw-semibold text-secondary">Password</label>
                    </div>
                    <div class="password-field-wrapper">
                        <div class="input-group">
                            <span class="input-group-text bg-light text-muted"><i class="fa-solid fa-key"></i></span>
                            <input type="password" class="form-control pe-5" id="password" name="password" 
                                   placeholder="Enter your password" required>
                        </div>
                        <button type="button" class="password-toggle-btn" data-target="password" title="Show/Hide Password">
                            <i class="fa-regular fa-eye"></i>
                        </button>
                    </div>
                </div>

                <button type="submit" class="btn btn-primary w-100 py-2 mb-3 shadow-sm">
                    <i class="fa-solid fa-arrow-right-to-bracket me-2"></i> Sign In
                </button>
            </form>

            <div class="text-center pt-2 border-top">
                <p class="small text-muted mb-0">
                    New customer? 
                    <a href="<%= loginContext %>/register" class="fw-semibold text-primary text-decoration-none ms-1">
                        Register Account
                    </a>
                </p>
            </div>

            <!-- 1-Click Simple Quick Fill (Only Customer & Admin) -->
            <div class="mt-4 p-3 bg-light rounded-3 border small">
                <div class="d-flex justify-content-between align-items-center mb-2">
                    <span class="fw-bold text-secondary text-uppercase" style="font-size: 0.75rem; letter-spacing: 0.5px;">
                        <i class="fa-solid fa-bolt me-1 text-primary"></i> 1-Click Quick Demo Login
                    </span>
                    <span class="badge bg-secondary-subtle text-secondary" style="font-size: 0.65rem;">Tap to auto-fill</span>
                </div>
                <div class="row g-2">
                    <div class="col-6">
                        <button type="button" class="btn btn-outline-primary btn-sm w-100 p-2 text-start rounded-3" 
                                onclick="quickFill('rahul@gmail.com', 'Customer@123')" title="Click to fill Customer credentials">
                            <div class="fw-bold text-primary"><i class="fa-solid fa-user me-1"></i> Customer Login</div>
                            <div class="text-muted" style="font-size: 0.72rem;">rahul@gmail.com</div>
                            <div class="text-secondary fw-semibold" style="font-size: 0.72rem;">Password: Customer@123</div>
                        </button>
                    </div>
                    <div class="col-6">
                        <button type="button" class="btn btn-outline-danger btn-sm w-100 p-2 text-start rounded-3" 
                                onclick="quickFill('admin@smartqueue.com', 'Admin@123')" title="Click to fill Admin credentials">
                            <div class="fw-bold text-danger"><i class="fa-solid fa-shield me-1"></i> Admin Login</div>
                            <div class="text-muted" style="font-size: 0.72rem;">admin@smartqueue.com</div>
                            <div class="text-secondary fw-semibold" style="font-size: 0.72rem;">Password: Admin@123</div>
                        </button>
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>

<script>
function quickFill(user, pass) {
    var emailInput = document.getElementById('email');
    var passInput = document.getElementById('password');
    if (emailInput && passInput) {
        emailInput.value = user;
        passInput.value = pass;
        passInput.focus();
    }
}
</script>
        </div>
    </div>
</div>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />
