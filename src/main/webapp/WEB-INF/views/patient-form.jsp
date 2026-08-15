<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<jsp:include page="/WEB-INF/views/header.jsp"/>

<h2 class="mb-3">
    <c:choose>
        <c:when test="${empty patient}">Add Patient</c:when>
        <c:otherwise>Edit Patient</c:otherwise>
    </c:choose>
</h2>

<c:if test="${not empty error}">
    <div class="alert alert-danger"><c:out value="${error}"/></div>
</c:if>

<div class="card shadow-sm">
    <div class="card-body">
        <form method="post" action="<c:url value='/patients'/>">
            <input type="hidden" name="action" value="save">
            <input type="hidden" name="id" value="${patient.id}">
            <div class="row">
                <div class="col-md-4 mb-3">
                    <label class="form-label" for="name">Name</label>
                    <input class="form-control" id="name" name="name" required value="<c:out value='${patient.name}'/>">
                </div>
                <div class="col-md-2 mb-3">
                    <label class="form-label" for="age">Age</label>
                    <input type="number" min="0" max="150" class="form-control" id="age" name="age"
                           value="<c:out value='${patient.age}'/>">
                </div>
                <div class="col-md-3 mb-3">
                    <label class="form-label" for="gender">Gender</label>
                    <select class="form-select" id="gender" name="gender">
                        <option value="">Select</option>
                        <option <c:if test="${patient.gender == 'Male'}">selected</c:if>>Male</option>
                        <option <c:if test="${patient.gender == 'Female'}">selected</c:if>>Female</option>
                        <option <c:if test="${patient.gender == 'Other'}">selected</c:if>>Other</option>
                    </select>
                </div>
                <div class="col-md-3 mb-3">
                    <label class="form-label" for="bloodGroup">Blood group</label>
                    <select class="form-select" id="bloodGroup" name="bloodGroup">
                        <option value="">Select</option>
                        <c:forEach var="bg" items="${'A+,A-,B+,B-,AB+,AB-,O+,O-'}">
                            <option <c:if test="${patient.bloodGroup == bg}">selected</c:if>><c:out value="${bg}"/></option>
                        </c:forEach>
                    </select>
                </div>
            </div>
            <div class="row">
                <div class="col-md-4 mb-3">
                    <label class="form-label" for="phone">Phone</label>
                    <input class="form-control" id="phone" name="phone" value="<c:out value='${patient.phone}'/>">
                </div>
                <div class="col-md-8 mb-3">
                    <label class="form-label" for="address">Address</label>
                    <input class="form-control" id="address" name="address" value="<c:out value='${patient.address}'/>">
                </div>
            </div>
            <div class="mb-3">
                <label class="form-label" for="medicalHistory">Medical history</label>
                <textarea class="form-control" id="medicalHistory" name="medicalHistory" rows="3"><c:out value="${patient.medicalHistory}"/></textarea>
            </div>
            <div class="row">
                <div class="col-md-6 mb-3">
                    <label class="form-label" for="email">Login email (optional)</label>
                    <input type="email" class="form-control" id="email" name="email" placeholder="For patient login account">
                </div>
                <div class="col-md-6 mb-3">
                    <label class="form-label" for="password">Login password (optional)</label>
                    <input type="password" class="form-control" id="password" name="password"
                           placeholder="Leave blank = no login / keep existing">
                </div>
            </div>
            <button type="submit" class="btn btn-primary">Save Patient</button>
            <a class="btn btn-outline-secondary" href="<c:url value='/patients'/>">Cancel</a>
        </form>
    </div>
</div>

<jsp:include page="/WEB-INF/views/footer.jsp"/>
