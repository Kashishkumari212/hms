<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<jsp:include page="/WEB-INF/views/header.jsp"/>

<div class="d-flex justify-content-between align-items-center mb-3">
    <h2 class="mb-0">Patients</h2>
    <c:if test="${sessionScope.user.role == 'ADMIN'}">
        <a class="btn btn-primary" href="<c:url value='/patients?action=new'/>">
            <i class="bi bi-plus-circle me-1"></i>Add Patient
        </a>
    </c:if>
</div>

<c:if test="${not empty error}">
    <div class="alert alert-danger"><c:out value="${error}"/></div>
</c:if>
<c:if test="${not empty param.error}">
    <div class="alert alert-danger"><c:out value="${param.error}"/></div>
</c:if>
<c:if test="${not empty param.success}">
    <div class="alert alert-success"><c:out value="${param.success}"/></div>
</c:if>

<form class="row g-2 mb-3" method="get" action="<c:url value='/patients'/>">
    <div class="col-md-6">
        <input class="form-control" type="search" name="search" placeholder="Search by patient name or phone..."
               value="<c:out value='${search}'/>">
    </div>
    <div class="col-md-auto">
        <button class="btn btn-outline-primary" type="submit"><i class="bi bi-search me-1"></i>Search</button>
        <c:if test="${not empty search}">
            <a class="btn btn-outline-secondary" href="<c:url value='/patients'/>">Clear</a>
        </c:if>
    </div>
</form>

<div class="card shadow-sm">
    <div class="table-responsive">
        <table class="table table-hover mb-0 align-middle">
            <thead class="table-light">
            <tr>
                <th>ID</th><th>Name</th><th>Age</th><th>Gender</th><th>Blood</th>
                <th>Phone</th><th>Medical History</th>
                <c:if test="${sessionScope.user.role == 'ADMIN'}"><th>Actions</th></c:if>
            </tr>
            </thead>
            <tbody>
            <c:forEach var="p" items="${patients}">
                <tr>
                    <td><c:out value="${p.id}"/></td>
                    <td><c:out value="${p.name}"/></td>
                    <td><c:out value="${p.age}"/></td>
                    <td><c:out value="${p.gender}"/></td>
                    <td><c:out value="${p.bloodGroup}"/></td>
                    <td><c:out value="${p.phone}"/></td>
                    <td><c:out value="${p.medicalHistory}"/></td>
                    <c:if test="${sessionScope.user.role == 'ADMIN'}">
                        <td class="text-nowrap">
                            <a class="btn btn-sm btn-outline-warning"
                               href="<c:url value='/patients?action=edit&id=${p.id}'/>">Edit</a>
                            <form class="d-inline" method="post" action="<c:url value='/patients'/>"
                                  onsubmit="return confirm('Delete this patient?');">
                                <input type="hidden" name="action" value="delete">
                                <input type="hidden" name="id" value="${p.id}">
                                <button type="submit" class="btn btn-sm btn-outline-danger">Delete</button>
                            </form>
                        </td>
                    </c:if>
                </tr>
            </c:forEach>
            <c:if test="${empty patients}">
                <tr><td colspan="8" class="text-center text-muted py-3">No patients found.</td></tr>
            </c:if>
            </tbody>
        </table>
    </div>
</div>

<jsp:include page="/WEB-INF/views/footer.jsp"/>
