<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isErrorPage="true" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Error - HMS</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
</head>
<body class="bg-light">
<div class="container py-5">
    <div class="row justify-content-center">
        <div class="col-md-7">
            <div class="card shadow-sm border-danger">
                <div class="card-body p-4 text-center">
                    <h2 class="text-danger">Something went wrong</h2>
                    <p class="text-muted">
                        <c:choose>
                            <c:when test="${not empty pageContext.exception}">
                                <c:out value="${pageContext.exception.message}"/>
                            </c:when>
                            <c:otherwise>Page not found or the request could not be completed.</c:otherwise>
                        </c:choose>
                    </p>
                    <p class="small text-muted">Check that MySQL is running, db.properties has the right
                    password, and schema.sql has been imported (see README.md).</p>
                    <a class="btn btn-primary" href="<c:url value='/dashboard'/>">Go to Dashboard</a>
                </div>
            </div>
        </div>
    </div>
</div>
</body>
</html>
