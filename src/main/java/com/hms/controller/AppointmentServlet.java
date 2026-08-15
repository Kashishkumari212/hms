package com.hms.controller;

import com.hms.dao.AppointmentDAO;
import com.hms.dao.DoctorDAO;
import com.hms.dao.PatientDAO;
import com.hms.model.Appointment;
import com.hms.model.Doctor;
import com.hms.model.Patient;
import com.hms.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.sql.Date;
import java.time.LocalDate;
import java.util.List;
import java.util.Set;

/**
 * Appointment controller.
 *  GET  /appointments                -> list filtered by role
 *  GET  /appointments?action=book    -> booking form (Admin/Patient)
 *  POST action=insert                -> book (checks date + double-booking)
 *  POST action=status&id=&status=    -> Admin/Doctor updates status
 *  POST action=cancel&id=            -> Patient cancels own appointment
 *  POST action=delete&id=            -> Admin deletes
 */
@WebServlet("/appointments")
public class AppointmentServlet extends HttpServlet {

    private static final Set<String> STATUSES = Set.of("BOOKED", "COMPLETED", "CANCELLED");

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String action = param(req, "action", "list");
        if ("book".equals(action) || "new".equals(action)) {
            showBookForm(req, resp, null);
            return;
        }
        try {
            req.setAttribute("appointments", loadForRole(req));
        } catch (Exception e) {
            req.setAttribute("error", "Could not load appointments: " + e.getMessage());
            req.setAttribute("appointments", List.of());
        }
        req.getRequestDispatcher("/WEB-INF/views/appointment-list.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String action = param(req, "action", "");
        try {
            switch (action) {
                case "insert" -> insert(req, resp);
                case "status" -> updateStatus(req, resp);
                case "cancel" -> cancel(req, resp);
                case "delete" -> delete(req, resp);
                default -> resp.sendRedirect(req.getContextPath() + "/appointments?error=Unknown%20action");
            }
        } catch (Exception e) {
            req.setAttribute("error", "Failed: " + e.getMessage());
            req.setAttribute("appointments", safeLoad(req));
            req.getRequestDispatcher("/WEB-INF/views/appointment-list.jsp").forward(req, resp);
        }
    }

    private void insert(HttpServletRequest req, HttpServletResponse resp) throws Exception {
        User user = currentUser(req);
        if (!("ADMIN".equals(user.getRole()) || "PATIENT".equals(user.getRole()))) {
            redirect(req, resp, "Only Admin or Patient can book appointments");
            return;
        }
        int doctorId = parseInt(req.getParameter("doctorId"), 0);
        String dateStr = trim(req.getParameter("appointmentDate"));
        String timeSlot = trim(req.getParameter("timeSlot"));
        String reason = trim(req.getParameter("reason"));

        int patientId;
        if ("PATIENT".equals(user.getRole())) {
            Patient own = new PatientDAO().findByUserId(user.getId());
            if (own == null) {
                showBookForm(req, resp, "No patient profile found for your account. Contact Admin.");
                return;
            }
            patientId = own.getId(); // never trust a patientId sent by a PATIENT
        } else {
            patientId = parseInt(req.getParameter("patientId"), 0);
        }

        LocalDate date;
        try {
            date = LocalDate.parse(dateStr);
        } catch (Exception e) {
            showBookForm(req, resp, "Please choose a valid appointment date.");
            return;
        }
        if (doctorId == 0 || patientId == 0 || timeSlot.isEmpty()) {
            showBookForm(req, resp, "Doctor, patient, date and time slot are required.");
            return;
        }
        if (date.isBefore(LocalDate.now())) {
            showBookForm(req, resp, "Appointment date cannot be in the past.");
            return;
        }

        AppointmentDAO dao = new AppointmentDAO();
        Date sqlDate = Date.valueOf(date);
        if (dao.isSlotBooked(doctorId, sqlDate, timeSlot)) {
            showBookForm(req, resp, "This time slot is already booked for the selected doctor. Pick another slot.");
            return;
        }

        Appointment a = new Appointment();
        a.setPatientId(patientId);
        a.setDoctorId(doctorId);
        a.setAppointmentDate(sqlDate);
        a.setTimeSlot(timeSlot);
        a.setReason(reason);
        a.setStatus("BOOKED");
        dao.insert(a);
        redirect(req, resp, null); // success -> list
    }

    private void updateStatus(HttpServletRequest req, HttpServletResponse resp) throws Exception {
        User user = currentUser(req);
        int id = parseInt(req.getParameter("id"), 0);
        String status = trim(req.getParameter("status")).toUpperCase();
        if (!STATUSES.contains(status)) {
            redirect(req, resp, "Invalid status");
            return;
        }
        AppointmentDAO dao = new AppointmentDAO();
        Appointment appt = dao.findById(id);
        if (appt == null) {
            redirect(req, resp, "Appointment not found");
            return;
        }
        if ("DOCTOR".equals(user.getRole())) {
            Doctor own = new DoctorDAO().findByUserId(user.getId());
            if (own == null || own.getId() != appt.getDoctorId()) {
                redirect(req, resp, "You can only update your own appointments");
                return;
            }
        } else if (!"ADMIN".equals(user.getRole())) {
            redirect(req, resp, "Not allowed");
            return;
        }
        dao.updateStatus(id, status);
        redirect(req, resp, null);
    }

    private void cancel(HttpServletRequest req, HttpServletResponse resp) throws Exception {
        User user = currentUser(req);
        int id = parseInt(req.getParameter("id"), 0);
        AppointmentDAO dao = new AppointmentDAO();
        Appointment appt = dao.findById(id);
        if (appt == null) {
            redirect(req, resp, "Appointment not found");
            return;
        }
        if ("PATIENT".equals(user.getRole())) {
            Patient own = new PatientDAO().findByUserId(user.getId());
            if (own == null || own.getId() != appt.getPatientId()) {
                redirect(req, resp, "You can only cancel your own appointments");
                return;
            }
            dao.updateStatus(id, "CANCELLED");
        } else if ("ADMIN".equals(user.getRole())) {
            dao.updateStatus(id, "CANCELLED");
        } else {
            redirect(req, resp, "Not allowed");
            return;
        }
        redirect(req, resp, null);
    }

    private void delete(HttpServletRequest req, HttpServletResponse resp) throws Exception {
        User user = currentUser(req);
        if (!"ADMIN".equals(user.getRole())) {
            redirect(req, resp, "Only Admin can delete appointments");
            return;
        }
        new AppointmentDAO().delete(parseInt(req.getParameter("id"), 0));
        redirect(req, resp, null);
    }

    private List<Appointment> loadForRole(HttpServletRequest req) throws Exception {
        User user = currentUser(req);
        AppointmentDAO dao = new AppointmentDAO();
        if ("ADMIN".equals(user.getRole())) {
            return dao.findAll();
        }
        if ("DOCTOR".equals(user.getRole())) {
            Doctor doctor = new DoctorDAO().findByUserId(user.getId());
            return doctor == null ? List.of() : dao.findByDoctorId(doctor.getId());
        }
        Patient patient = new PatientDAO().findByUserId(user.getId());
        return patient == null ? List.of() : dao.findByPatientId(patient.getId());
    }

    private List<Appointment> safeLoad(HttpServletRequest req) {
        try {
            return loadForRole(req);
        } catch (Exception e) {
            return List.of();
        }
    }

    private void showBookForm(HttpServletRequest req, HttpServletResponse resp, String error)
            throws ServletException, IOException {
        try {
            showBookFormChecked(req, resp, error);
        } catch (ServletException | IOException e) {
            throw e;
        } catch (Exception e) {
            throw new ServletException(e);
        }
    }

    private void showBookFormChecked(HttpServletRequest req, HttpServletResponse resp, String error)
            throws Exception {
        User user = currentUser(req);
        if ("DOCTOR".equals(user.getRole())) {
            req.setAttribute("appointments", loadForRole(req));
            req.setAttribute("error", "Doctors cannot book appointments. Ask the patient/Admin to book.");
            req.getRequestDispatcher("/WEB-INF/views/appointment-list.jsp").forward(req, resp);
            return;
        }
        req.setAttribute("doctors", new DoctorDAO().findAll());
        if ("ADMIN".equals(user.getRole())) {
            req.setAttribute("patients", new PatientDAO().findAll());
        } else {
            req.setAttribute("patient", new PatientDAO().findByUserId(user.getId()));
        }
        req.setAttribute("today", LocalDate.now().toString());
        if (error != null) {
            req.setAttribute("error", error);
        }
        req.getRequestDispatcher("/WEB-INF/views/appointment-form.jsp").forward(req, resp);
    }

    /** Redirect to list; message == null means a generic success, else error=message. */
    private void redirect(HttpServletRequest req, HttpServletResponse resp, String errorMessage)
            throws IOException {
        String base = req.getContextPath() + "/appointments";
        if (errorMessage != null) {
            resp.sendRedirect(base + "?error=" + URLEncoder.encode(errorMessage, StandardCharsets.UTF_8));
        } else {
            String ok = URLEncoder.encode("Appointment updated successfully", StandardCharsets.UTF_8);
            resp.sendRedirect(base + "?success=" + ok);
        }
    }

    private User currentUser(HttpServletRequest req) {
        return (User) req.getSession().getAttribute("user");
    }

    private String param(HttpServletRequest req, String name, String fallback) {
        String v = req.getParameter(name);
        return v == null ? fallback : v;
    }

    private String trim(String s) { return s == null ? "" : s.trim(); }

    private int parseInt(String s, int fallback) {
        try { return Integer.parseInt(s.trim()); } catch (Exception e) { return fallback; }
    }
}
