<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Login - HMS</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">
</head>
<body class="bg-light">
<div class="container">
    <div class="row justify-content-center align-items-center vh-100">
        <div class="col-md-5 col-lg-4">
            <div class="card shadow-sm">
                <div class="card-body p-4">
                    <div class="text-center mb-4">
                        <i class="bi bi-hospital-fill display-5 text-primary"></i>
                        <h3 class="mt-2">Hospital Management System</h3>
                        <p class="text-muted mb-0">Sign in to continue</p>
                    </div>

                    <c:if test="${not empty error}">
                        <div class="alert alert-danger" role="alert"><c:out value="${error}"/></div>
                    </c:if>
                    <c:if test="${not empty param.success}">
                        <div class="alert alert-success" role="alert"><c:out value="${param.success}"/></div>
                    </c:if>

                    <form method="post" action="<c:url value='/login'/>">
                        <div class="mb-3">
                            <label for="email" class="form-label">Email</label>
                            <input type="email" class="form-control" id="email" name="email" required
                                   placeholder="admin@hms.com">
                        </div>
                        <div class="mb-3">
                            <label for="password" class="form-label">Password</label>
                            <input type="password" class="form-control" id="password" name="password" required
                                   placeholder="Password">
                        </div>
                        <button type="submit" class="btn btn-primary w-100">
                            <i class="bi bi-box-arrow-in-right me-1"></i>Login
                        </button>
                    </form>

                    <p class="text-center mt-3 mb-0">
                        New patient?
                        <a href="<c:url value='/register'/>">Create an account</a>
                    </p>
                </div>
            </div>

            <div class="card shadow-sm mt-3">
                <div class="card-body small">
                    <strong>Demo logins (from database/schema.sql):</strong>
                    <ul class="mb-0 mt-1">
                        <li>Admin &mdash; admin@hms.com / admin123</li>
                        <li>Doctor &mdash; doctor@hms.com / doctor123</li>
                        <li>Patient &mdash; patient@hms.com / patient123</li>
                    </ul>
                </div>
            </div>
        </div>
    </div>
</div>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
