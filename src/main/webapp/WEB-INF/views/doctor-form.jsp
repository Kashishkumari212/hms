<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<jsp:include page="/WEB-INF/views/header.jsp"/>

<h2 class="mb-3">
    <c:choose>
        <c:when test="${empty doctor}">Add Doctor</c:when>
        <c:otherwise>Edit Doctor</c:otherwise>
    </c:choose>
</h2>

<c:if test="${not empty error}">
    <div class="alert alert-danger"><c:out value="${error}"/></div>
</c:if>

<div class="card shadow-sm">
    <div class="card-body">
        <form method="post" action="<c:url value='/doctors'/>">
            <input type="hidden" name="action" value="save">
            <input type="hidden" name="id" value="${doctor.id}">
            <div class="row">
                <div class="col-md-6 mb-3">
                    <label class="form-label" for="name">Name</label>
                    <input class="form-control" id="name" name="name" required value="<c:out value='${doctor.name}'/>">
                </div>
                <div class="col-md-6 mb-3">
                    <label class="form-label" for="specialization">Specialization</label>
                    <input class="form-control" id="specialization" name="specialization" required
                           value="<c:out value='${doctor.specialization}'/>">
                </div>
            </div>
            <div class="row">
                <div class="col-md-4 mb-3">
                    <label class="form-label" for="qualification">Qualification</label>
                    <input class="form-control" id="qualification" name="qualification"
                           value="<c:out value='${doctor.qualification}'/>">
                </div>
                <div class="col-md-4 mb-3">
                    <label class="form-label" for="experienceYears">Experience (years)</label>
                    <input type="number" min="0" class="form-control" id="experienceYears" name="experienceYears"
                           value="<c:out value='${doctor.experienceYears}'/>">
                </div>
                <div class="col-md-4 mb-3">
                    <label class="form-label" for="phone">Phone</label>
                    <input class="form-control" id="phone" name="phone" value="<c:out value='${doctor.phone}'/>">
                </div>
            </div>
            <div class="row">
                <div class="col-md-6 mb-3">
                    <label class="form-label" for="email">Email</label>
                    <input type="email" class="form-control" id="email" name="email" required
                           value="<c:out value='${doctor.email}'/>">
                </div>
                <div class="col-md-6 mb-3">
                    <label class="form-label" for="password">Login password (optional)</label>
                    <input type="password" class="form-control" id="password" name="password"
                           placeholder="Leave blank = no login / keep existing">
                    <div class="form-text">If given for a doctor without a login, a DOCTOR account is created with this email.</div>
                </div>
            </div>
            <button type="submit" class="btn btn-primary">Save Doctor</button>
            <a class="btn btn-outline-secondary" href="<c:url value='/doctors'/>">Cancel</a>
        </form>
    </div>
</div>

<jsp:include page="/WEB-INF/views/footer.jsp"/>
