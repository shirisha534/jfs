<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    String footerAppPath = request.getContextPath();
%>
    <footer class="app-footer">
        <div class="container text-center">
            <div class="row align-items-center">
                <div class="col-md-6 text-md-start mb-2 mb-md-0">
                    <span class="fw-semibold text-primary"><i class="fa-solid fa-users-line"></i> Smart Queue System</span> &copy; <%= java.time.Year.now() %> - Academic Project Edition
                </div>
                <div class="col-md-6 text-md-end text-muted small">
                    Powered by Java Servlets &bull; JSP &bull; JDBC &bull; MySQL
                </div>
            </div>
        </div>
    </footer>

    <!-- Bootstrap 5 Bundle JS -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
    
    <!-- Application Main JS -->
    <script src="<%= footerAppPath %>/static/js/main.js"></script>
</body>
</html>
