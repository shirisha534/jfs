<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    String err404Context = request.getContextPath();
%>
<jsp:include page="/WEB-INF/views/common/header.jsp">
    <jsp:param name="title" value="404 - Page Not Found" />
</jsp:include>

<div class="auth-wrapper">
    <div class="card p-5 text-center shadow-sm" style="max-width: 500px;">
        <div class="text-primary mb-3">
            <i class="fa-solid fa-map-location-dot fa-4x"></i>
        </div>
        <h2 class="fw-bold text-dark">404 - Page Not Found</h2>
        <p class="text-muted mb-4">
            The requested destination or endpoint could not be found on this server.
        </p>
        <div>
            <a href="<%= err404Context %>/home" class="btn btn-primary px-4">
                <i class="fa-solid fa-house me-1"></i> Return Home
            </a>
        </div>
    </div>
</div>

<jsp:include page="/WEB-INF/views/common/footer.jsp" />
