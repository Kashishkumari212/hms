<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<jsp:include page="/WEB-INF/views/header.jsp"/>

<div class="d-flex justify-content-between align-items-center mb-3">
    <h2 class="mb-0">Doctors</h2>
    <c:if test="${sessionScope.user.role == 'ADMIN'}">
        <a class="btn btn-primary" href="<c:url value='/doctors?action=new'/>">
            <i class="bi bi-plus-circle me-1"></i>Add Doctor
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

<div class="card shadow-sm">
    <div class="table-responsive">
        <table class="table table-hover mb-0 align-middle">
            <thead class="table-light">
            <tr>
                <th>ID</th><th>Name</th><th>Specialization</th><th>Qualification</th>
                <th>Experience</th><th>Phone</th><th>Email</th>
                <c:if test="${sessionScope.user.role == 'ADMIN'}"><th>Actions</th></c:if>
            </tr>
            </thead>
            <tbody>
            <c:forEach var="d" items="${doctors}">
                <tr>
                    <td><c:out value="${d.id}"/></td>
                    <td><c:out value="${d.name}"/></td>
                    <td><c:out value="${d.specialization}"/></td>
                    <td><c:out value="${d.qualification}"/></td>
                    <td><c:out value="${d.experienceYears}"/> yrs</td>
                    <td><c:out value="${d.phone}"/></td>
                    <td><c:out value="${d.email}"/></td>
                    <c:if test="${sessionScope.user.role == 'ADMIN'}">
                        <td class="text-nowrap">
                            <a class="btn btn-sm btn-outline-warning"
                               href="<c:url value='/doctors?action=edit&id=${d.id}'/>">Edit</a>
                            <form class="d-inline" method="post" action="<c:url value='/doctors'/>"
                                  onsubmit="return confirm('Delete this doctor?');">
                                <input type="hidden" name="action" value="delete">
                                <input type="hidden" name="id" value="${d.id}">
                                <button type="submit" class="btn btn-sm btn-outline-danger">Delete</button>
                            </form>
                        </td>
                    </c:if>
                </tr>
            </c:forEach>
            <c:if test="${empty doctors}">
                <tr><td colspan="8" class="text-center text-muted py-3">No doctors found.</td></tr>
            </c:if>
            </tbody>
        </table>
    </div>
</div>

<jsp:include page="/WEB-INF/views/footer.jsp"/>
