package com.hms.controller;

import com.hms.dao.DoctorDAO;
import com.hms.dao.UserDAO;
import com.hms.model.Doctor;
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
 * Doctor CRUD controller (ADMIN only for create/edit/delete).
 * URLs: /doctors (list), /doctors?action=new|edit&id=.., POST action=save|delete.
 * Follows Post-Redirect-Get: after POST we redirect, so refresh never re-submits.
 */
@WebServlet("/doctors")
public class DoctorServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String action = param(req, "action", "list");
        try {
            if ("new".equals(action)) {
                if (!isAdmin(req)) { deny(req, resp, "Only Admin can add doctors."); return; }
                req.getRequestDispatcher("/WEB-INF/views/doctor-form.jsp").forward(req, resp);
            } else if ("edit".equals(action)) {
                if (!isAdmin(req)) { deny(req, resp, "Only Admin can edit doctors."); return; }
                Doctor doctor = new DoctorDAO().findById(parseInt(req.getParameter("id"), 0));
                if (doctor == null) { deny(req, resp, "Doctor not found."); return; }
                req.setAttribute("doctor", doctor);
                req.getRequestDispatcher("/WEB-INF/views/doctor-form.jsp").forward(req, resp);
            } else {
                showList(req, resp, null);
            }
        } catch (Exception e) {
            showList(req, resp, "Could not load doctors: " + e.getMessage());
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String action = param(req, "action", "save");
        if (!isAdmin(req)) {
            resp.sendRedirect(req.getContextPath() + "/doctors?error=Only%20Admin%20can%20do%20that");
            return;
        }
        try {
            if ("delete".equals(action)) {
                new DoctorDAO().delete(parseInt(req.getParameter("id"), 0));
                redirect(resp, req, "/doctors", "Doctor deleted successfully");
            } else {
                save(req, resp);
            }
        } catch (SQLException e) {
            // FK error when the doctor already has appointments.
            showList(req, resp, "Cannot delete this doctor if appointments exist. Delete/cancel appointments first. ("
                    + e.getMessage() + ")");
        } catch (Exception e) {
            showList(req, resp, "Save failed: " + e.getMessage());
        }
    }

    private void save(HttpServletRequest req, HttpServletResponse resp)
            throws Exception {
        DoctorDAO doctorDAO = new DoctorDAO();
        int id = parseInt(req.getParameter("id"), 0);

        Doctor doctor = new Doctor();
        doctor.setId(id);
        doctor.setName(trim(req.getParameter("name")));
        doctor.setSpecialization(trim(req.getParameter("specialization")));
        doctor.setQualification(trim(req.getParameter("qualification")));
        doctor.setExperienceYears(parseInt(req.getParameter("experienceYears"), 0));
        doctor.setPhone(trim(req.getParameter("phone")));
        doctor.setEmail(trim(req.getParameter("email")));
        String password = req.getParameter("password");

        if (doctor.getName().isEmpty() || doctor.getEmail().isEmpty()) {
            req.setAttribute("error", "Doctor name and email are required.");
            req.setAttribute("doctor", doctor);
            req.getRequestDispatcher("/WEB-INF/views/doctor-form.jsp").forward(req, resp);
            return;
        }
        if (!isValidEmail(doctor.getEmail())) {
            req.setAttribute("error", "Please enter a valid email address.");
            req.setAttribute("doctor", doctor);
            req.getRequestDispatcher("/WEB-INF/views/doctor-form.jsp").forward(req, resp);
            return;
        }
        if (!doctor.getPhone().isEmpty() && !isValidPhone(doctor.getPhone())) {
            req.setAttribute("error", "Phone number should have at least 10 digits.");
            req.setAttribute("doctor", doctor);
            req.getRequestDispatcher("/WEB-INF/views/doctor-form.jsp").forward(req, resp);
            return;
        }

        if (id == 0) {
            // New doctor: optionally create a DOCTOR login if a password was given.
            if (password != null && !password.isEmpty()) {
                doctor.setUserId(createDoctorLogin(doctor, password, req, resp));
                if (doctor.getUserId() == null) {
                    return; // error already forwarded by createDoctorLogin
                }
            }
            doctorDAO.insert(doctor);
        } else {
            // Existing doctor: keep the linked login account unchanged.
            Doctor existing = doctorDAO.findById(id);
            doctor.setUserId(existing == null ? null : existing.getUserId());
            if (doctor.getUserId() == null && password != null && !password.isEmpty()) {
                doctor.setUserId(createDoctorLogin(doctor, password, null, null));
                if (doctor.getUserId() == null) {
                    req.setAttribute("error", "That email is already registered. Leave password blank or use a new email.");
                    req.setAttribute("doctor", doctor);
                    req.getRequestDispatcher("/WEB-INF/views/doctor-form.jsp").forward(req, resp);
                    return;
                }
            }
            doctorDAO.update(doctor);
        }
        redirect(resp, req, "/doctors", "Doctor saved successfully");
    }

    /** Creates the linked DOCTOR user. Returns new user id, or null (error forwarded if resp != null). */
    private Integer createDoctorLogin(Doctor doctor, String password,
                                      HttpServletRequest req, HttpServletResponse resp) throws Exception {
        UserDAO userDAO = new UserDAO();
        if (userDAO.findByEmail(doctor.getEmail()) != null) {
            if (req != null && resp != null) {
                req.setAttribute("error", "That email is already registered. Leave password blank or use a new email.");
                req.setAttribute("doctor", doctor);
                req.getRequestDispatcher("/WEB-INF/views/doctor-form.jsp").forward(req, resp);
            }
            return null;
        }
        User user = new User();
        user.setFullName(doctor.getName());
        user.setEmail(doctor.getEmail());
        user.setPassword(PasswordUtil.hash(password));
        user.setRole("DOCTOR");
        user.setPhone(doctor.getPhone());
        return userDAO.insert(user);
    }

    private void showList(HttpServletRequest req, HttpServletResponse resp, String error)
            throws ServletException, IOException {
        try {
            req.setAttribute("doctors", new DoctorDAO().findAll());
        } catch (Exception e) {
            req.setAttribute("doctors", java.util.Collections.emptyList());
            if (error == null) {
                error = "Could not load doctors: " + e.getMessage();
            }
        }
        if (error != null) {
            req.setAttribute("error", error);
        }
        req.getRequestDispatcher("/WEB-INF/views/doctor-list.jsp").forward(req, resp);
    }

    private void deny(HttpServletRequest req, HttpServletResponse resp, String message)
            throws ServletException, IOException {
        showList(req, resp, message);
    }

    private boolean isAdmin(HttpServletRequest req) {
        User user = (User) req.getSession().getAttribute("user");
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
