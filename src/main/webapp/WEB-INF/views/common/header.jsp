<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    String appPath = request.getContextPath();
    String pageTitle = request.getParameter("title");
    if (pageTitle == null || pageTitle.isEmpty()) {
        pageTitle = "Smart Queue and Wait-Time Estimator";
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><%= pageTitle %></title>
    
    <!-- Bootstrap 5 CSS -->
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css">
    
    <!-- Font Awesome 6 Icons -->
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.1/css/all.min.css">
    
    <!-- Custom Application CSS -->
    <link rel="stylesheet" href="<%= appPath %>/static/css/style.css">
    
    <script>
        window.APP_CONTEXT_PATH = "<%= appPath %>";
    </script>
</head>
<body>
