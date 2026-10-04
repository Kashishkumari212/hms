<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<jsp:include page="/WEB-INF/views/header.jsp"/>

<h2 class="mb-1">Welcome, <c:out value="${sessionScope.user.fullName}"/></h2>
<p class="text-muted">
    Logged in as <strong><c:out value="${sessionScope.user.role}"/></strong>
    <c:if test="${sessionScope.user.role == 'DOCTOR' and not empty doctor}">
        &middot; <c:out value="${doctor.specialization}"/>
    </c:if>
</p>

<c:if test="${not empty error}">
    <div class="alert alert-danger"><c:out value="${error}"/></div>
</c:if>
<c:if test="${not empty param.success}">
    <div class="alert alert-success"><c:out value="${param.success}"/></div>
</c:if>

<%-- ============ ADMIN STATS ============ --%>
<c:if test="${sessionScope.user.role == 'ADMIN'}">
    <div class="row g-3 mb-4">
        <div class="col-md-3">
            <div class="card text-bg-primary shadow-sm h-100">
                <div class="card-body">
                    <div class="small text-uppercase">Doctors</div>
                    <div class="display-6"><c:out value="${totalDoctors}"/></div>
                </div>
            </div>
        </div>
        <div class="col-md-3">
            <div class="card text-bg-success shadow-sm h-100">
                <div class="card-body">
                    <div class="small text-uppercase">Patients</div>
                    <div class="display-6"><c:out value="${totalPatients}"/></div>
                </div>
            </div>
        </div>
        <div class="col-md-3">
            <div class="card text-bg-warning shadow-sm h-100">
                <div class="card-body">
                    <div class="small text-uppercase">Appointments (today)</div>
                    <div class="display-6"><c:out value="${todayAppointments}"/></div>
                </div>
            </div>
        </div>
        <div class="col-md-3">
            <div class="card text-bg-info shadow-sm h-100">
                <div class="card-body">
                    <div class="small text-uppercase">Appointments (total)</div>
                    <div class="display-6"><c:out value="${totalAppointments}"/></div>
                </div>
            </div>
        </div>
    </div>
    <div class="mb-3">
        <a class="btn btn-primary me-2" href="<c:url value='/doctors?action=new'/>">Add Doctor</a>
        <a class="btn btn-success me-2" href="<c:url value='/patients?action=new'/>">Add Patient</a>
        <a class="btn btn-warning" href="<c:url value='/appointments?action=book'/>">Book Appointment</a>
    </div>
</c:if>

<c:if test="${sessionScope.user.role == 'ADMIN' and not empty todayAppointmentsList}">
    <div class="card shadow-sm mb-4">
        <div class="card-header fw-bold">Today's Appointments</div>
        <div class="table-responsive">
            <table class="table table-hover mb-0 align-middle">
                <thead class="table-light">
                <tr><th>Time</th><th>Doctor</th><th>Patient</th><th>Reason</th><th>Status</th></tr>
                </thead>
                <tbody>
                <c:forEach var="a" items="${todayAppointmentsList}">
                    <tr>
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
                    </tr>
                </c:forEach>
                </tbody>
            </table>
        </div>
    </div>
</c:if>

<%-- ============ DOCTOR / PATIENT STATS ============ --%>
<c:if test="${sessionScope.user.role == 'DOCTOR'}">
    <div class="row g-3 mb-4">
        <div class="col-md-4">
            <div class="card text-bg-primary shadow-sm h-100">
                <div class="card-body">
                    <div class="small text-uppercase">My Appointments</div>
                    <div class="display-6"><c:out value="${empty totalAppointments ? 0 : totalAppointments}"/></div>
                </div>
            </div>
        </div>
    </div>
    <c:if test="${empty doctor}">
        <div class="alert alert-warning">No doctor profile is linked to your login yet. Ask Admin to link it.</div>
    </c:if>
</c:if>

<c:if test="${sessionScope.user.role == 'PATIENT'}">
    <div class="row g-3 mb-4">
        <div class="col-md-4">
            <div class="card text-bg-success shadow-sm h-100">
                <div class="card-body">
                    <div class="small text-uppercase">My Appointments</div>
                    <div class="display-6"><c:out value="${empty totalAppointments ? 0 : totalAppointments}"/></div>
                </div>
            </div>
        </div>
    </div>
    <div class="mb-3">
        <a class="btn btn-primary" href="<c:url value='/appointments?action=book'/>">Book a New Appointment</a>
    </div>
    <c:if test="${empty patient}">
        <div class="alert alert-warning">No patient profile is linked to your login yet. Contact Admin.</div>
    </c:if>
</c:if>

<%-- ============ APPOINTMENT TABLE (all roles, data filtered by servlet) ============ --%>
<c:if test="${not empty appointments}">
    <div class="card shadow-sm">
        <div class="card-header fw-bold">
            <c:choose>
                <c:when test="${sessionScope.user.role == 'ADMIN'}">All Appointments</c:when>
                <c:when test="${sessionScope.user.role == 'DOCTOR'}">My Appointments</c:when>
                <c:otherwise>My Appointments</c:otherwise>
            </c:choose>
        </div>
        <div class="table-responsive">
            <table class="table table-hover mb-0 align-middle">
                <thead class="table-light">
                <tr>
                    <th>Date</th><th>Time</th><th>Doctor</th><th>Patient</th><th>Reason</th><th>Status</th>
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
                    </tr>
                </c:forEach>
                </tbody>
            </table>
        </div>
    </div>
</c:if>

<jsp:include page="/WEB-INF/views/footer.jsp"/>
