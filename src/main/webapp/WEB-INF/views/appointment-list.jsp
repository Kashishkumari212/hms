<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<jsp:include page="/WEB-INF/views/header.jsp"/>

<div class="d-flex justify-content-between align-items-center mb-3">
    <h2 class="mb-0">Appointments</h2>
    <c:if test="${sessionScope.user.role != 'DOCTOR'}">
        <a class="btn btn-primary" href="<c:url value='/appointments?action=book'/>">
            <i class="bi bi-calendar-plus me-1"></i>Book Appointment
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
                <th>Date</th><th>Time</th><th>Doctor</th><th>Patient</th><th>Reason</th><th>Status</th><th>Action</th>
            </tr>
            </thead>
            <tbody>
            <c:forEach var="a" items="${appointments}">
                <tr>
                    <td><c:out value="${a.appointmentDate}"/></td>
                    <td><c:out value="${a.timeSlot}"/></td>
                    <td><c:out value="${a.doctorName}"/> <span class="text-muted">(<c:out value="${a.specialization}"/>)</span></td>
                    <td><c:out value="${a.patientName}"/></td>
                    <td><c:out value="${a.reason}"/></td>
                    <td>
                        <c:choose>
                            <c:when test="${a.status == 'BOOKED'}"><span class="badge text-bg-primary">BOOKED</span></c:when>
                            <c:when test="${a.status == 'COMPLETED'}"><span class="badge text-bg-success">COMPLETED</span></c:when>
                            <c:otherwise><span class="badge text-bg-secondary">CANCELLED</span></c:otherwise>
                        </c:choose>
                    </td>
                    <td class="text-nowrap">
                        <%-- Doctor/Admin: change status of a BOOKED appointment --%>
                        <c:if test="${(sessionScope.user.role == 'ADMIN' or sessionScope.user.role == 'DOCTOR') and a.status == 'BOOKED'}">
                            <form class="d-inline-flex gap-1" method="post" action="<c:url value='/appointments'/>">
                                <input type="hidden" name="action" value="status">
                                <input type="hidden" name="id" value="${a.id}">
                                <select class="form-select form-select-sm" name="status">
                                    <option value="BOOKED" selected>BOOKED</option>
                                    <option value="COMPLETED">COMPLETED</option>
                                    <option value="CANCELLED">CANCELLED</option>
                                </select>
                                <button type="submit" class="btn btn-sm btn-outline-secondary">Update</button>
                            </form>
                        </c:if>
                        <%-- Patient: cancel own BOOKED appointment --%>
                        <c:if test="${sessionScope.user.role == 'PATIENT' and a.status == 'BOOKED'}">
                            <form class="d-inline" method="post" action="<c:url value='/appointments'/>"
                                  onsubmit="return confirm('Cancel this appointment?');">
                                <input type="hidden" name="action" value="cancel">
                                <input type="hidden" name="id" value="${a.id}">
                                <button type="submit" class="btn btn-sm btn-outline-danger">Cancel</button>
                            </form>
                        </c:if>
                        <%-- Admin: delete row permanently --%>
                        <c:if test="${sessionScope.user.role == 'ADMIN'}">
                            <form class="d-inline" method="post" action="<c:url value='/appointments'/>"
                                  onsubmit="return confirm('Delete this appointment permanently?');">
                                <input type="hidden" name="action" value="delete">
                                <input type="hidden" name="id" value="${a.id}">
                                <button type="submit" class="btn btn-sm btn-outline-danger">Delete</button>
                            </form>
                        </c:if>
                    </td>
                </tr>
            </c:forEach>
            <c:if test="${empty appointments}">
                <tr><td colspan="7" class="text-center text-muted py-3">No appointments found.</td></tr>
            </c:if>
            </tbody>
        </table>
    </div>
</div>

<jsp:include page="/WEB-INF/views/footer.jsp"/>
