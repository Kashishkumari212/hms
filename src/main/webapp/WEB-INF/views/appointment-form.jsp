<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<jsp:include page="/WEB-INF/views/header.jsp"/>

<h2 class="mb-3">Book Appointment</h2>

<c:if test="${not empty error}">
    <div class="alert alert-danger"><c:out value="${error}"/></div>
</c:if>

<div class="card shadow-sm">
    <div class="card-body">
        <form method="post" action="<c:url value='/appointments'/>">
            <input type="hidden" name="action" value="insert">

            <c:if test="${sessionScope.user.role == 'ADMIN'}">
                <div class="mb-3">
                    <label class="form-label" for="patientId">Patient</label>
                    <select class="form-select" id="patientId" name="patientId" required>
                        <option value="">Select patient</option>
                        <c:forEach var="p" items="${patients}">
                            <option value="${p.id}"><c:out value="${p.name}"/> (Age <c:out value="${p.age}"/>, <c:out value="${p.bloodGroup}"/>)</option>
                        </c:forEach>
                    </select>
                </div>
            </c:if>
            <c:if test="${sessionScope.user.role == 'PATIENT'}">
                <div class="mb-3">
                    <label class="form-label">Patient</label>
                    <input class="form-control" value="<c:out value='${patient.name}'/>" readonly>
                    <div class="form-text">You are booking for yourself.</div>
                </div>
            </c:if>

            <div class="mb-3">
                <label class="form-label" for="doctorId">Doctor</label>
                <select class="form-select" id="doctorId" name="doctorId" required>
                    <option value="">Select doctor</option>
                    <c:forEach var="d" items="${doctors}">
                        <option value="${d.id}"><c:out value="${d.name}"/> &mdash; <c:out value="${d.specialization}"/></option>
                    </c:forEach>
                </select>
            </div>

            <div class="row">
                <div class="col-md-6 mb-3">
                    <label class="form-label" for="appointmentDate">Date</label>
                    <input type="date" class="form-control" id="appointmentDate" name="appointmentDate"
                           min="${today}" required>
                </div>
                <div class="col-md-6 mb-3">
                    <label class="form-label" for="timeSlot">Time slot</label>
                    <select class="form-select" id="timeSlot" name="timeSlot" required>
                        <option value="">Select slot</option>
                        <c:forEach var="slot" items="${'09:00-10:00,10:00-11:00,11:00-12:00,12:00-13:00,16:00-17:00,17:00-18:00,18:00-19:00'}">
                            <option value="<c:out value='${slot}'/>"><c:out value="${slot}"/></option>
                        </c:forEach>
                    </select>
                </div>
            </div>

            <div class="mb-3">
                <label class="form-label" for="reason">Reason for visit</label>
                <textarea class="form-control" id="reason" name="reason" rows="3"
                          placeholder="e.g. Fever since 2 days"></textarea>
            </div>

            <button type="submit" class="btn btn-primary">Book Appointment</button>
            <a class="btn btn-outline-secondary" href="<c:url value='/appointments'/>">Cancel</a>
        </form>
    </div>
</div>

<jsp:include page="/WEB-INF/views/footer.jsp"/>
