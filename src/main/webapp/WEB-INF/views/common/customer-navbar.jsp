<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.smartqueue.model.User" %>
<%
    String navContext = request.getContextPath();
    User navUser = (User) session.getAttribute("currentUser");
    String userName = (navUser != null) ? navUser.getName() : "Customer";
    String currentAction = request.getParameter("action");
    String currentURI = request.getRequestURI();
    boolean isDash = currentURI.contains("/dashboard") && (currentAction == null || currentAction.isEmpty());
    boolean isGen = "generate".equalsIgnoreCase(currentAction) || currentURI.contains("generate");
    boolean isTrack = "track".equalsIgnoreCase(currentAction) || currentURI.contains("track");
    boolean isHist = "history".equalsIgnoreCase(currentAction) || currentURI.contains("history");
%>
<nav class="navbar navbar-expand-lg app-navbar sticky-top">
    <div class="container-fluid px-lg-4">
        <a class="navbar-brand" href="<%= navContext %>/customer/dashboard">
            <i class="fa-solid fa-users-line"></i>
            <span>SmartQueue</span>
        </a>

        <button class="navbar-toggler border-0" type="button" data-bs-toggle="collapse" data-bs-target="#customerNavContent">
            <span class="navbar-toggler-icon"></span>
        </button>

        <div class="collapse navbar-collapse" id="customerNavContent">
            <ul class="navbar-nav me-auto mb-2 mb-lg-0 ms-lg-4">
                <li class="nav-item">
                    <a class="nav-link px-3 <%= isDash ? "active" : "" %>" 
                       href="<%= navContext %>/customer/dashboard">
                        <i class="fa-solid fa-house me-1"></i> Dashboard
                    </a>
                </li>
                <li class="nav-item">
                    <a class="nav-link px-3 <%= isGen ? "active" : "" %>" 
                       href="<%= navContext %>/customer/token?action=generate">
                        <i class="fa-solid fa-ticket me-1"></i> Create Token
                    </a>
                </li>
                <li class="nav-item">
                    <a class="nav-link px-3 <%= isTrack ? "active" : "" %>" 
                       href="<%= navContext %>/customer/token?action=track">
                        <i class="fa-solid fa-satellite-dish me-1"></i> Live Tracker
                    </a>
                </li>
                <li class="nav-item">
                    <a class="nav-link px-3 <%= isHist ? "active" : "" %>" 
                       href="<%= navContext %>/customer/token?action=history">
                        <i class="fa-solid fa-clock-rotate-left me-1"></i> Token History
                    </a>
                </li>
            </ul>

            <div class="d-flex align-items-center gap-3">
                <div class="user-profile-badge">
                    <i class="fa-solid fa-circle-user"></i>
                    <span><%= userName %></span>
                    <span class="badge bg-primary text-white ms-1">Customer</span>
                </div>
                <a href="<%= navContext %>/logout" class="btn btn-outline-danger btn-sm px-3" onclick="return confirmAction('Are you sure you want to log out?');">
                    <i class="fa-solid fa-right-from-bracket me-1"></i> Logout
                </a>
            </div>
        </div>
    </div>
</nav>
