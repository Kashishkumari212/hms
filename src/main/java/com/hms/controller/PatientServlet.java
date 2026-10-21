package com.hms.controller;

import com.hms.dao.PatientDAO;
import com.hms.dao.UserDAO;
import com.hms.model.Patient;
import com.hms.model.User;
import com.hms.util.PasswordUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.sql.SQLException;

/**
 * Patient CRUD controller.
 * ADMIN: full CRUD. DOCTOR: read-only list. PATIENT: redirected to dashboard.
 * URLs: /patients (list), /patients?action=new|edit&id=.., POST action=save|delete.
 */
@WebServlet("/patients")
public class PatientServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        User user = currentUser(req);
        if ("PATIENT".equals(user.getRole())) {
            resp.sendRedirect(req.getContextPath() + "/dashboard");
            return;
        }
        String action = param(req, "action", "list");
        try {
            if ("new".equals(action)) {
                if (!isAdmin(user)) { showList(req, resp, "Only Admin can add patients."); return; }
                req.getRequestDispatcher("/WEB-INF/views/patient-form.jsp").forward(req, resp);
            } else if ("edit".equals(action)) {
                if (!isAdmin(user)) { showList(req, resp, "Only Admin can edit patients."); return; }
                Patient patient = new PatientDAO().findById(parseInt(req.getParameter("id"), 0));
                if (patient == null) { showList(req, resp, "Patient not found."); return; }
                req.setAttribute("patient", patient);
                req.getRequestDispatcher("/WEB-INF/views/patient-form.jsp").forward(req, resp);
            } else {
                showList(req, resp, null);
            }
        } catch (Exception e) {
            showList(req, resp, "Could not load patients: " + e.getMessage());
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        if (!isAdmin(currentUser(req))) {
            resp.sendRedirect(req.getContextPath() + "/patients?error=Only%20Admin%20can%20do%20that");
            return;
        }
        String action = param(req, "action", "save");
        try {
            if ("delete".equals(action)) {
                new PatientDAO().delete(parseInt(req.getParameter("id"), 0));
                redirect(resp, req, "/patients", "Patient deleted successfully");
            } else {
                save(req, resp);
            }
        } catch (SQLException e) {
            showList(req, resp, "Cannot delete this patient if appointments exist. Delete appointments first. ("
                    + e.getMessage() + ")");
        } catch (Exception e) {
            showList(req, resp, "Save failed: " + e.getMessage());
        }
    }

    private void save(HttpServletRequest req, HttpServletResponse resp) throws Exception {
        PatientDAO patientDAO = new PatientDAO();
        int id = parseInt(req.getParameter("id"), 0);

        Patient patient = new Patient();
        patient.setId(id);
        patient.setName(trim(req.getParameter("name")));
        patient.setAge(parseInt(req.getParameter("age"), 0));
        patient.setGender(trim(req.getParameter("gender")));
        patient.setBloodGroup(trim(req.getParameter("bloodGroup")));
        patient.setPhone(trim(req.getParameter("phone")));
        patient.setAddress(trim(req.getParameter("address")));
        patient.setMedicalHistory(trim(req.getParameter("medicalHistory")));
        String email = trim(req.getParameter("email"));
        String password = req.getParameter("password");

        if (patient.getName().isEmpty()) {
            req.setAttribute("error", "Patient name is required.");
            req.setAttribute("patient", patient);
            req.getRequestDispatcher("/WEB-INF/views/patient-form.jsp").forward(req, resp);
            return;
        }
        if (!email.isEmpty() && !isValidEmail(email)) {
            req.setAttribute("error", "Please enter a valid login email, or leave it blank.");
            req.setAttribute("patient", patient);
            req.getRequestDispatcher("/WEB-INF/views/patient-form.jsp").forward(req, resp);
            return;
        }
        if (!patient.getPhone().isEmpty() && !isValidPhone(patient.getPhone())) {
            req.setAttribute("error", "Phone number should have at least 10 digits.");
            req.setAttribute("patient", patient);
            req.getRequestDispatcher("/WEB-INF/views/patient-form.jsp").forward(req, resp);
            return;
        }

        if (id == 0) {
            // New patient: optionally create a PATIENT login if email+password given.
            if (!email.isEmpty() && password != null && !password.isEmpty()) {
                Integer userId = createPatientLogin(patient, email, password);
                if (userId == null) {
                    req.setAttribute("error", "That email is already registered. Leave login fields blank or use a new email.");
                    req.setAttribute("patient", patient);
                    req.getRequestDispatcher("/WEB-INF/views/patient-form.jsp").forward(req, resp);
                    return;
                }
                patient.setUserId(userId);
            }
            patientDAO.insert(patient);
        } else {
            Patient existing = patientDAO.findById(id);
            patient.setUserId(existing == null ? null : existing.getUserId());
            if (patient.getUserId() == null && !email.isEmpty()
                    && password != null && !password.isEmpty()) {
                Integer userId = createPatientLogin(patient, email, password);
                if (userId == null) {
                    req.setAttribute("error", "That email is already registered. Leave login fields blank or use a new email.");
                    req.setAttribute("patient", patient);
                    req.getRequestDispatcher("/WEB-INF/views/patient-form.jsp").forward(req, resp);
                    return;
                }
                patient.setUserId(userId);
            }
            patientDAO.update(patient);
        }
        redirect(resp, req, "/patients", "Patient saved successfully");
    }

    private Integer createPatientLogin(Patient patient, String email, String password) throws Exception {
        UserDAO userDAO = new UserDAO();
        if (userDAO.findByEmail(email) != null) {
            return null;
        }
        User user = new User();
        user.setFullName(patient.getName());
        user.setEmail(email);
        user.setPassword(PasswordUtil.hash(password));
        user.setRole("PATIENT");
        user.setPhone(patient.getPhone());
        return userDAO.insert(user);
    }

    private void showList(HttpServletRequest req, HttpServletResponse resp, String error)
            throws ServletException, IOException {
        try {
            String search = req.getParameter("search");
            req.setAttribute("search", search);
            req.setAttribute("patients", new PatientDAO().findBySearch(search));
        } catch (Exception e) {
            req.setAttribute("patients", java.util.Collections.emptyList());
            if (error == null) {
                error = "Could not load patients: " + e.getMessage();
            }
        }
        if (error != null) {
            req.setAttribute("error", error);
        }
        req.getRequestDispatcher("/WEB-INF/views/patient-list.jsp").forward(req, resp);
    }

    private User currentUser(HttpServletRequest req) {
        return (User) req.getSession().getAttribute("user");
    }

    private boolean isAdmin(User user) {
        return user != null && "ADMIN".equals(user.getRole());
    }

    private void redirect(HttpServletResponse resp, HttpServletRequest req, String path, String message)
            throws IOException {
        String encoded = URLEncoder.encode(message, StandardCharsets.UTF_8);
        resp.sendRedirect(req.getContextPath() + path + "?success=" + encoded);
    }

    private String param(HttpServletRequest req, String name, String fallback) {
        String v = req.getParameter(name);
        return v == null ? fallback : v;
    }

    private String trim(String s) { return s == null ? "" : s.trim(); }

    /** Basic check: something@something.something */
    private boolean isValidEmail(String email) {
        int at = email.indexOf('@');
        return at > 0 && email.indexOf('.', at) > at + 1;
    }

    /** At least 10 digits (spaces/hyphens ignored). */
    private boolean isValidPhone(String phone) {
        return phone.replaceAll("[^0-9]", "").length() >= 10;
    }

    private int parseInt(String s, int fallback) {
        try { return Integer.parseInt(s.trim()); } catch (Exception e) { return fallback; }
    }
}
