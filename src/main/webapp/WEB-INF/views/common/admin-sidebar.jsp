<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    String adminSideContext = request.getContextPath();
    String currentURI = request.getRequestURI();
%>
<aside class="admin-sidebar">
    <div>
        <div class="sidebar-header">
            <a href="<%= adminSideContext %>/admin/dashboard" class="d-flex align-items-center gap-2 text-decoration-none">
                <i class="fa-solid fa-users-line fa-xl text-info"></i>
                <span class="brand-title">SmartQueue Admin</span>
            </a>
            <div class="small text-secondary mt-1">Staff Operations Console</div>
        </div>

        <ul class="sidebar-menu">
            <li>
                <a href="<%= adminSideContext %>/admin/dashboard" class="<%= currentURI.contains("/dashboard") ? "active" : "" %>">
                    <i class="fa-solid fa-gauge-high"></i>
                    <span>Dashboard Overview</span>
                </a>
            </li>
            <li>
                <a href="<%= adminSideContext %>/admin/queue" class="<%= currentURI.contains("/queue") ? "active" : "" %>">
                    <i class="fa-solid fa-list-ol"></i>
                    <span>Queue Management</span>
                </a>
            </li>
            <li>
                <a href="<%= adminSideContext %>/admin/customers" class="<%= currentURI.contains("/customers") ? "active" : "" %>">
                    <i class="fa-solid fa-address-book"></i>
                    <span>Customer Directory</span>
                </a>
            </li>
            <li>
                <a href="<%= adminSideContext %>/admin/services" class="<%= currentURI.contains("/services") ? "active" : "" %>">
                    <i class="fa-solid fa-sliders"></i>
                    <span>Service Categories</span>
                </a>
            </li>
            <li>
                <a href="<%= adminSideContext %>/admin/reports" class="<%= currentURI.contains("/reports") ? "active" : "" %>">
                    <i class="fa-solid fa-chart-line"></i>
                    <span>Reports &amp; Analytics</span>
                </a>
            </li>
        </ul>
    </div>

    <div class="sidebar-footer">
        <a href="<%= adminSideContext %>/logout" class="text-danger text-decoration-none d-flex align-items-center gap-2 small" onclick="return confirmAction('Log out of staff session?');">
            <i class="fa-solid fa-arrow-right-from-bracket"></i>
            <span>Log Out Securely</span>
        </a>
    </div>
</aside>
