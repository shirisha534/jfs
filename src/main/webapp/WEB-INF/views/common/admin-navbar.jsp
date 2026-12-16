<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.smartqueue.model.User" %>
<%
    String adminNavContext = request.getContextPath();
    User adminUser = (User) session.getAttribute("currentUser");
    String adminName = (adminUser != null) ? adminUser.getName() : "Administrator";
    String adminRole = (adminUser != null) ? adminUser.getRole() : "ADMIN";
%>
<nav class="navbar navbar-expand-lg app-navbar sticky-top">
    <div class="container-fluid px-3">
        <a class="navbar-brand d-lg-none" href="<%= adminNavContext %>/admin/dashboard">
            <i class="fa-solid fa-users-line"></i>
            <span>SmartQueue Staff</span>
        </a>

        <div class="d-none d-lg-flex align-items-center gap-2">
            <span class="live-indicator">
                <span class="live-dot" id="adminSyncDot"></span>
                <span id="adminSyncLabel">Live System Active</span>
            </span>
        </div>

        <div class="ms-auto d-flex align-items-center gap-3">
            <div class="user-profile-badge">
                <i class="fa-solid fa-user-shield text-primary"></i>
                <span class="fw-semibold"><%= adminName %></span>
                <span class="badge bg-danger text-white ms-1"><%= adminRole %></span>
            </div>

            <a href="<%= adminNavContext %>/logout" class="btn btn-outline-danger btn-sm px-3" onclick="return confirmAction('Are you sure you want to log out of the admin panel?');">
                <i class="fa-solid fa-right-from-bracket me-1"></i> Logout
            </a>
        </div>
    </div>
</nav>
