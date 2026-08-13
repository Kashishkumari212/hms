<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Hospital Management System</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">
</head>
<body class="bg-light">
<nav class="navbar navbar-expand-lg navbar-dark bg-primary shadow-sm">
    <div class="container">
        <a class="navbar-brand fw-bold" href="<c:url value='/dashboard'/>">
            <i class="bi bi-hospital me-2"></i>HMS
        </a>
        <button class="navbar-toggler" type="button" data-bs-toggle="collapse" data-bs-target="#hmsNav">
            <span class="navbar-toggler-icon"></span>
        </button>
        <div class="collapse navbar-collapse" id="hmsNav">
            <ul class="navbar-nav me-auto">
                <li class="nav-item">
                    <a class="nav-link" href="<c:url value='/dashboard'/>">Dashboard</a>
                </li>
                <li class="nav-item">
                    <a class="nav-link" href="<c:url value='/doctors'/>">Doctors</a>
                </li>
                <c:if test="${sessionScope.user.role != 'PATIENT'}">
                    <li class="nav-item">
                        <a class="nav-link" href="<c:url value='/patients'/>">Patients</a>
                    </li>
                </c:if>
                <li class="nav-item">
                    <a class="nav-link" href="<c:url value='/appointments'/>">Appointments</a>
                </li>
            </ul>
            <span class="navbar-text text-white me-3">
                <i class="bi bi-person-circle me-1"></i>
                <c:out value="${sessionScope.user.fullName}"/>
                (<c:out value="${sessionScope.user.role}"/>)
            </span>
            <a class="btn btn-outline-light btn-sm" href="<c:url value='/logout'/>">
                <i class="bi bi-box-arrow-right me-1"></i>Logout
            </a>
        </div>
    </div>
</nav>
<main class="container py-4">
