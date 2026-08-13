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
import jakarta.servlet.http.HttpSession;

import java.io.IOException;

/**
 * Patient self-registration: creates a PATIENT login in users
 * and a linked patient record in patients, then logs the user in.
 */
@WebServlet("/register")
public class RegisterServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        if (session != null && session.getAttribute("user") != null) {
            resp.sendRedirect(req.getContextPath() + "/dashboard");
            return;
        }
        req.getRequestDispatcher("/WEB-INF/views/register.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String fullName = trim(req.getParameter("fullName"));
        String email = trim(req.getParameter("email"));
        String phone = trim(req.getParameter("phone"));
        String password = req.getParameter("password");
        String confirm = req.getParameter("confirmPassword");
        int age = parseInt(req.getParameter("age"), 0);
        String gender = trim(req.getParameter("gender"));
        String bloodGroup = trim(req.getParameter("bloodGroup"));

        UserDAO userDAO = new UserDAO();
        try {
            if (fullName.isEmpty() || email.isEmpty() || password == null || password.isEmpty()) {
                fail(req, resp, "Name, email and password are required.");
                return;
            }
            if (!password.equals(confirm)) {
                fail(req, resp, "Passwords do not match.");
                return;
            }
            if (userDAO.findByEmail(email) != null) {
                fail(req, resp, "An account with this email already exists. Please login.");
                return;
            }

            User user = new User();
            user.setFullName(fullName);
            user.setEmail(email);
            user.setPassword(PasswordUtil.hash(password));
            user.setRole("PATIENT");
            user.setPhone(phone);
            int userId = userDAO.insert(user);

            Patient patient = new Patient();
            patient.setUserId(userId);
            patient.setName(fullName);
            patient.setAge(age);
            patient.setGender(gender);
            patient.setBloodGroup(bloodGroup);
            patient.setPhone(phone);
            new PatientDAO().insert(patient);

            user.setId(userId);
            HttpSession session = req.getSession(true);
            session.setAttribute("user", user);
            resp.sendRedirect(req.getContextPath() + "/dashboard");
        } catch (Exception e) {
            fail(req, resp, "Registration failed: " + e.getMessage());
        }
    }

    private void fail(HttpServletRequest req, HttpServletResponse resp, String message)
            throws ServletException, IOException {
        req.setAttribute("error", message);
        req.getRequestDispatcher("/WEB-INF/views/register.jsp").forward(req, resp);
    }

    private String trim(String s) {
        return s == null ? "" : s.trim();
    }

    private int parseInt(String s, int fallback) {
        try {
            return Integer.parseInt(s.trim());
        } catch (Exception e) {
            return fallback;
        }
    }
}
