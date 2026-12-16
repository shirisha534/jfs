<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    String regContext = request.getContextPath();
    String errorMessage = (String) request.getAttribute("errorMessage");
    String name = (String) request.getAttribute("name");
    String email = (String) request.getAttribute("email");
    String phone = (String) request.getAttribute("phone");
%>
<jsp:include page="/WEB-INF/views/common/header.jsp">
    <jsp:param name="title" value="Customer Registration - Smart Queue System" />
</jsp:include>

<div class="auth-wrapper">
    <div class="auth-card card" style="max-width: 500px;">
        <div class="auth-header">
            <div class="auth-logo-icon">
                <i class="fa-solid fa-user-plus"></i>
            </div>
            <h3 class="fw-bold mb-1">Customer Registration</h3>
            <p class="text-muted small mb-0">Create your account to obtain tokens and monitor wait-times</p>
        </div>

        <div class="auth-body">
            <!-- Server Error Display -->
            <% if (errorMessage != null && !errorMessage.isEmpty()) { %>
                <div class="alert alert-danger alert-dismissible fade show d-flex align-items-center small" role="alert">
                    <i class="fa-solid fa-triangle-exclamation me-2"></i>
                    <div><%= errorMessage %></div>
                    <button type="button" class="btn-close ms-auto" data-bs-dismiss="alert"></button>
                </div>
            <% } %>

            <!-- Client Validation Message -->
            <div id="clientValidationMsg" class="alert alert-warning small d-none"></div>

            <form action="<%= regContext %>/register" method="post" id="registerForm">
                <div class="mb-3">
                    <label for="name" class="form-label small fw-semibold text-secondary">Full Name</label>
                    <div class="input-group">
                        <span class="input-group-text bg-light text-muted"><i class="fa-regular fa-user"></i></span>
                        <input type="text" class="form-control" id="name" name="name" 
                               value="<%= name != null ? name : "" %>" 
                               placeholder="e.g. Rahul Sharma" required autofocus>
                    </div>
                </div>

                <div class="mb-3">
                    <label for="email" class="form-label small fw-semibold text-secondary">Email Address</label>
                    <div class="input-group">
                        <span class="input-group-text bg-light text-muted"><i class="fa-regular fa-envelope"></i></span>
                        <input type="email" class="form-control" id="email" name="email" 
                               value="<%= email != null ? email : "" %>" 
                               placeholder="name@example.com" required>
                    </div>
                </div>

                <div class="mb-3">
                    <label for="phone" class="form-label small fw-semibold text-secondary">Phone Number</label>
                    <div class="input-group">
                        <span class="input-group-text bg-light text-muted"><i class="fa-solid fa-phone"></i></span>
                        <input type="tel" class="form-control" id="phone" name="phone" 
                               value="<%= phone != null ? phone : "" %>" 
                               placeholder="10-digit mobile number" required>
                    </div>
                </div>

                <div class="mb-3">
                    <label for="password" class="form-label small fw-semibold text-secondary">Password (Min. 6 chars)</label>
                    <div class="password-field-wrapper">
                        <div class="input-group">
                            <span class="input-group-text bg-light text-muted"><i class="fa-solid fa-lock"></i></span>
                            <input type="password" class="form-control pe-5" id="password" name="password" 
                                   placeholder="Create a strong password" required minlength="6">
                        </div>
                        <button type="button" class="password-toggle-btn" data-target="password" title="Show/Hide Password">
                            <i class="fa-regular fa-eye"></i>
                        </button>
                    </div>
                </div>

                <div class="mb-3">
                    <label for="confirmPassword" class="form-label small fw-semibold text-secondary">Confirm Password</label>
                    <div class="password-field-wrapper">
                        <div class="input-group">
                            <span class="input-group-text bg-light text-muted"><i class="fa-solid fa-shield-halved"></i></span>
                            <input type="password" class="form-control pe-5" id="confirmPassword" name="confirmPassword" 
                                   placeholder="Re-enter your password" required minlength="6">
                        </div>
                        <button type="button" class="password-toggle-btn" data-target="confirmPassword" title="Show/Hide Password">
                            <i class="fa-regular fa-eye"></i>
                        </button>
                    </div>
                </div>

                <button type="submit" class="btn btn-primary w-100 py-2 mb-3 shadow-sm">
                    <i class="fa-solid fa-user-check me-2"></i> Register Account
                </button>
            </form>

            <div class="text-center pt-2 border-top">
                <p class="small text-muted mb-0">
                    Already registered? 
                    <a href="<%= regContext %>/login" class="fw-semibold text-primary text-decoration-none ms-1">
                        Sign In Here
                    </a>
                </p>
            </div>
        </div>
    </div>
</div>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />
