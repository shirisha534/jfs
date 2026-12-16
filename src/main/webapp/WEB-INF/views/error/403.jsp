<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    String errContext = request.getContextPath();
%>
<jsp:include page="/WEB-INF/views/common/header.jsp">
    <jsp:param name="title" value="403 - Access Denied" />
</jsp:include>

<div class="auth-wrapper">
    <div class="card p-5 text-center shadow-sm" style="max-width: 500px;">
        <div class="text-danger mb-3">
            <i class="fa-solid fa-shield-halved fa-4x"></i>
        </div>
        <h2 class="fw-bold text-dark">403 - Access Denied</h2>
        <p class="text-muted mb-4">
            You do not have administrative authorization to access this secured resource.
        </p>
        <div>
            <a href="<%= errContext %>/home" class="btn btn-primary px-4">
                <i class="fa-solid fa-house me-1"></i> Return to Dashboard
            </a>
        </div>
    </div>
</div>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />
