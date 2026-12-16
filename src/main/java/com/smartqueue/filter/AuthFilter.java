package com.smartqueue.filter;

import com.smartqueue.model.User;

import jakarta.servlet.Filter;
import jakarta.servlet.FilterChain;
import jakarta.servlet.FilterConfig;
import jakarta.servlet.ServletException;
import jakarta.servlet.ServletRequest;
import jakarta.servlet.ServletResponse;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;

/**
 * Security Filter for Role-Based Access Control and Session Verification.
 * Enforces role isolation: Customers cannot access admin routes; Admins cannot access customer routes.
 * Applies anti-caching headers on all authenticated pages.
 */
@WebFilter(filterName = "AuthFilter", urlPatterns = {"/customer/*", "/admin/*"})
public class AuthFilter implements Filter {

    @Override
    public void init(FilterConfig filterConfig) throws ServletException {
    }

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {

        HttpServletRequest httpRequest = (HttpServletRequest) request;
        HttpServletResponse httpResponse = (HttpServletResponse) response;

        // Prevent caching of protected pages
        httpResponse.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
        httpResponse.setHeader("Pragma", "no-cache");
        httpResponse.setDateHeader("Expires", 0);

        HttpSession session = httpRequest.getSession(false);
        User currentUser = (session != null) ? (User) session.getAttribute("currentUser") : null;

        String requestURI = httpRequest.getRequestURI();
        String contextPath = httpRequest.getContextPath();
        String pathWithinApp = requestURI.substring(contextPath.length());

        // Check if unauthenticated
        if (currentUser == null) {
            httpResponse.sendRedirect(contextPath + "/login?error=auth_required");
            return;
        }

        // Admin and Staff routes protection
        if (pathWithinApp.startsWith("/admin")) {
            if (!currentUser.isAdminOrStaff()) {
                httpResponse.sendRedirect(contextPath + "/customer/dashboard?error=access_denied");
                return;
            }
        }

        // Customer routes protection
        if (pathWithinApp.startsWith("/customer")) {
            if (currentUser.isAdminOrStaff()) {
                httpResponse.sendRedirect(contextPath + "/admin/dashboard?error=role_mismatch");
                return;
            }
        }

        chain.doFilter(request, response);
    }

    @Override
    public void destroy() {
    }
}
