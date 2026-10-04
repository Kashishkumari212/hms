package com.hms.controller;

import com.hms.dao.AppointmentDAO;
import com.hms.dao.DoctorDAO;
import com.hms.dao.PatientDAO;
import com.hms.model.Doctor;
import com.hms.model.Patient;
import com.hms.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;

/** Loads role-specific data (counts + own appointments) for dashboard.jsp. */
@WebServlet("/dashboard")
public class DashboardServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        User user = (User) req.getSession().getAttribute("user");
        try {
            AppointmentDAO appointmentDAO = new AppointmentDAO();
            if ("ADMIN".equals(user.getRole())) {
                req.setAttribute("totalDoctors", new DoctorDAO().count());
                req.setAttribute("totalPatients", new PatientDAO().count());
                req.setAttribute("totalAppointments", appointmentDAO.countAll());
                req.setAttribute("todayAppointments", appointmentDAO.countToday());
                req.setAttribute("todayAppointmentsList", appointmentDAO.findToday());
                req.setAttribute("appointments", appointmentDAO.findAll());
            } else if ("DOCTOR".equals(user.getRole())) {
                Doctor doctor = new DoctorDAO().findByUserId(user.getId());
                req.setAttribute("doctor", doctor);
                if (doctor != null) {
                    req.setAttribute("appointments", appointmentDAO.findByDoctorId(doctor.getId()));
                    req.setAttribute("totalAppointments", appointmentDAO.countByDoctor(doctor.getId()));
                }
            } else if ("PATIENT".equals(user.getRole())) {
                Patient patient = new PatientDAO().findByUserId(user.getId());
                req.setAttribute("patient", patient);
                if (patient != null) {
                    req.setAttribute("appointments", appointmentDAO.findByPatientId(patient.getId()));
                    req.setAttribute("totalAppointments", appointmentDAO.countByPatient(patient.getId()));
                }
            }
        } catch (Exception e) {
            req.setAttribute("error", "Could not load dashboard data: " + e.getMessage());
        }
        req.getRequestDispatcher("/WEB-INF/views/dashboard.jsp").forward(req, resp);
    }
}
