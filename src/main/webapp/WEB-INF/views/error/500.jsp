<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isErrorPage="true" %>
<%
    String err500Context = request.getContextPath();
%>
<jsp:include page="/WEB-INF/views/common/header.jsp">
    <jsp:param name="title" value="500 - Server Error" />
</jsp:include>

<div class="auth-wrapper">
    <div class="card p-5 text-center shadow-sm" style="max-width: 500px;">
        <div class="text-danger mb-3">
            <i class="fa-solid fa-triangle-exclamation fa-4x"></i>
        </div>
        <h2 class="fw-bold text-dark">500 - Application Error</h2>
        <p class="text-muted mb-4">
            An unexpected error occurred while processing your request. Please ensure MySQL server is running and check application logs.
        </p>
        <div>
            <a href="<%= err500Context %>/home" class="btn btn-primary px-4">
                <i class="fa-solid fa-house me-1"></i> Return Home
            </a>
        </div>
    </div>
</div>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />
