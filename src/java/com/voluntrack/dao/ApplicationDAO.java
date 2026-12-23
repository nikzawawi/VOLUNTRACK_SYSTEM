/*
 * To change this license header, choose License Headers in Project Properties.
 * To change this template file, choose Tools | Templates
 * and open the template in the editor.
 */
package com.voluntrack.dao;
import com.voluntrack.bean.ApplicationBean;
import com.voluntrack.util.DBConnection;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
/**
 *
 * @author nikmo
 */
public class ApplicationDAO {

    // SELECT asas: application + nama volunteer + info program + status kehadiran
    private static final String BASE_SELECT
            = "SELECT a.*, v.full_name, p.title, p.image_path, p.start_date, t.attendance_status "
            + "FROM applications a "
            + "JOIN volunteers v ON a.volunteer_id = v.volunteer_id "
            + "JOIN programs p ON a.program_id = p.program_id "
            + "LEFT JOIN attendance t ON t.application_id = a.application_id ";

    private ApplicationBean map(ResultSet rs) throws SQLException {
        ApplicationBean a = new ApplicationBean();
        a.setApplicationId(rs.getInt("application_id"));
        a.setVolunteerId(rs.getInt("volunteer_id"));
        a.setProgramId(rs.getInt("program_id"));
        a.setAdminId(rs.getInt("admin_id"));
        a.setStatus(rs.getString("status"));
        a.setRating(rs.getInt("rating"));
        a.setFeedbackComment(rs.getString("feedback_comment"));
        a.setFeedbackDate(rs.getString("feedback_date"));
        a.setAppliedDate(rs.getString("applied_date"));
        a.setVolunteerName(rs.getString("full_name"));
        a.setProgramTitle(rs.getString("title"));
        a.setProgramImage(rs.getString("image_path"));
        a.setProgramDate(rs.getString("start_date"));
        a.setAttendanceStatus(rs.getString("attendance_status"));
        return a;
    }

    private List<ApplicationBean> query(String sql, Integer param) {
        List<ApplicationBean> list = new ArrayList<>();
        try (Connection con = DBConnection.createConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            if (param != null) {
                ps.setInt(1, param);
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(map(rs));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    /** CREATE - volunteer mohon program */
    public boolean apply(int volunteerId, int programId) {
        String sql = "INSERT INTO applications (volunteer_id, program_id, status, applied_date) VALUES (?, ?, 'PENDING', CURDATE())";
        try (Connection con = DBConnection.createConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, volunteerId);
            ps.setInt(2, programId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    /** Semak volunteer sudah mohon program ni ke belum */
    public boolean hasApplied(int volunteerId, int programId) {
        String sql = "SELECT 1 FROM applications WHERE volunteer_id = ? AND program_id = ?";
        try (Connection con = DBConnection.createConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, volunteerId);
            ps.setInt(2, programId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    /** READ - semua permohonan seorang volunteer */
    public List<ApplicationBean> getByVolunteer(int volunteerId) {
        return query(BASE_SELECT + "WHERE a.volunteer_id = ? ORDER BY a.application_id DESC", volunteerId);
    }

    /** READ - semua permohonan (admin). programId = 0 maksudnya semua program */
    public List<ApplicationBean> getAll(int programId) {
        if (programId > 0) {
            return query(BASE_SELECT + "WHERE a.program_id = ? ORDER BY a.application_id DESC", programId);
        }
        return query(BASE_SELECT + "ORDER BY a.application_id DESC", null);
    }

    /** READ - permohonan PENDING terkini (dashboard) */
    public List<ApplicationBean> getPending(int limit) {
        return query(BASE_SELECT + "WHERE a.status = 'PENDING' ORDER BY a.applied_date DESC LIMIT " + limit, null);
    }

    /** READ - volunteer APPROVED untuk satu program (page attendance) */
    public List<ApplicationBean> getApprovedByProgram(int programId) {
        return query(BASE_SELECT + "WHERE a.program_id = ? AND a.status = 'APPROVED' ORDER BY v.full_name", programId);
    }

    /** READ - satu permohonan */
    public ApplicationBean getById(int id) {
        List<ApplicationBean> list = query(BASE_SELECT + "WHERE a.application_id = ?", id);
        return list.isEmpty() ? null : list.get(0);
    }

    /** UPDATE - admin approve / reject */
    public boolean updateStatus(int applicationId, String status, int adminId) {
        String sql = "UPDATE applications SET status = ?, admin_id = ? WHERE application_id = ?";
        try (Connection con = DBConnection.createConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, status);
            ps.setInt(2, adminId);
            ps.setInt(3, applicationId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    /** UPDATE - volunteer bagi rating & feedback (hanya permohonan sendiri) */
    public boolean saveFeedback(int applicationId, int volunteerId, int rating, String comment) {
        String sql = "UPDATE applications SET rating = ?, feedback_comment = ?, feedback_date = CURDATE() "
                + "WHERE application_id = ? AND volunteer_id = ?";
        try (Connection con = DBConnection.createConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, rating);
            ps.setString(2, comment);
            ps.setInt(3, applicationId);
            ps.setInt(4, volunteerId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    /** Dashboard - kira ikut status. Return map: PENDING=3, APPROVED=5, REJECTED=1 */
    public Map<String, Integer> countByStatus() {
        Map<String, Integer> map = new LinkedHashMap<>();
        map.put("APPROVED", 0);
        map.put("PENDING", 0);
        map.put("REJECTED", 0);
        String sql = "SELECT status, COUNT(*) AS total FROM applications GROUP BY status";
        try (Connection con = DBConnection.createConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                map.put(rs.getString("status"), rs.getInt("total"));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return map;
    }
}
