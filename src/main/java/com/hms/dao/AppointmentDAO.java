package com.hms.dao;

import com.hms.model.Appointment;
import com.hms.util.DBConnection;

import java.sql.Connection;
import java.sql.Date;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;

/** All SQL for the appointments table. List queries JOIN doctor/patient names for display. */
public class AppointmentDAO {

    private static final String SELECT_WITH_NAMES =
            "SELECT a.*, d.name AS doctor_name, d.specialization AS specialization, p.name AS patient_name "
            + "FROM appointments a "
            + "JOIN doctors d ON a.doctor_id = d.id "
            + "JOIN patients p ON a.patient_id = p.id ";

    private Appointment map(ResultSet rs) throws SQLException {
        Appointment a = new Appointment();
        a.setId(rs.getInt("id"));
        a.setPatientId(rs.getInt("patient_id"));
        a.setDoctorId(rs.getInt("doctor_id"));
        a.setAppointmentDate(rs.getDate("appointment_date"));
        a.setTimeSlot(rs.getString("time_slot"));
        a.setReason(rs.getString("reason"));
        a.setStatus(rs.getString("status"));
        a.setCreatedAt(rs.getTimestamp("created_at"));
        // Display columns added by the JOIN in SELECT_WITH_NAMES queries.
        a.setDoctorName(rs.getString("doctor_name"));
        a.setSpecialization(rs.getString("specialization"));
        a.setPatientName(rs.getString("patient_name"));
        return a;
    }

    private List<Appointment> queryList(String sql, int param) throws SQLException {
        List<Appointment> list = new ArrayList<>();
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            if (param >= 0) {
                ps.setInt(1, param);
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(map(rs));
                }
            }
        }
        return list;
    }

    public List<Appointment> findAll() throws SQLException {
        return queryList(SELECT_WITH_NAMES + "ORDER BY a.appointment_date DESC, a.time_slot", -1);
    }

    public List<Appointment> findByDoctorId(int doctorId) throws SQLException {
        return queryList(SELECT_WITH_NAMES
                + "WHERE a.doctor_id = ? ORDER BY a.appointment_date, a.time_slot", doctorId);
    }

    public List<Appointment> findByPatientId(int patientId) throws SQLException {
        return queryList(SELECT_WITH_NAMES
                + "WHERE a.patient_id = ? ORDER BY a.appointment_date DESC, a.time_slot", patientId);
    }

    public Appointment findById(int id) throws SQLException {
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(
                     SELECT_WITH_NAMES + "WHERE a.id = ?")) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? map(rs) : null;
            }
        }
    }

    public int insert(Appointment a) throws SQLException {
        String sql = "INSERT INTO appointments (patient_id, doctor_id, appointment_date, time_slot, reason, status) "
                + "VALUES (?, ?, ?, ?, ?, ?)";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setInt(1, a.getPatientId());
            ps.setInt(2, a.getDoctorId());
            ps.setDate(3, a.getAppointmentDate());
            ps.setString(4, a.getTimeSlot());
            ps.setString(5, a.getReason());
            ps.setString(6, a.getStatus());
            ps.executeUpdate();
            try (ResultSet keys = ps.getGeneratedKeys()) {
                if (keys.next()) {
                    return keys.getInt(1);
                }
            }
            throw new SQLException("Insert into appointments failed: no generated key");
        }
    }

    public void updateStatus(int id, String status) throws SQLException {
        String sql = "UPDATE appointments SET status = ? WHERE id = ?";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setString(1, status);
            ps.setInt(2, id);
            ps.executeUpdate();
        }
    }

    public void delete(int id) throws SQLException {
        String sql = "DELETE FROM appointments WHERE id = ?";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setInt(1, id);
            ps.executeUpdate();
        }
    }

    /** True if this doctor already has a non-cancelled appointment in this slot. */
    public boolean isSlotBooked(int doctorId, Date date, String timeSlot) throws SQLException {
        String sql = "SELECT COUNT(*) FROM appointments WHERE doctor_id = ? "
                + "AND appointment_date = ? AND time_slot = ? AND status <> 'CANCELLED'";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setInt(1, doctorId);
            ps.setDate(2, date);
            ps.setString(3, timeSlot);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() && rs.getInt(1) > 0;
            }
        }
    }

    public int countAll() throws SQLException {
        return count("SELECT COUNT(*) FROM appointments", -1);
    }

    public int countByDoctor(int doctorId) throws SQLException {
        return count("SELECT COUNT(*) FROM appointments WHERE doctor_id = ?", doctorId);
    }

    public int countByPatient(int patientId) throws SQLException {
        return count("SELECT COUNT(*) FROM appointments WHERE patient_id = ?", patientId);
    }

    /** Appointments scheduled for today, earliest slot first. */
    public List<Appointment> findToday() throws SQLException {
        return queryList(SELECT_WITH_NAMES
                + "WHERE a.appointment_date = CURDATE() ORDER BY a.time_slot", -1);
    }

    public int countToday() throws SQLException {
        return count("SELECT COUNT(*) FROM appointments WHERE appointment_date = CURDATE()", -1);
    }

    private int count(String sql, int param) throws SQLException {
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            if (param >= 0) {
                ps.setInt(1, param);
            }
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? rs.getInt(1) : 0;
            }
        }
    }
}
