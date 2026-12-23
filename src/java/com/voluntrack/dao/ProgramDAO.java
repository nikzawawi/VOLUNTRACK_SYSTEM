/*
 * To change this license header, choose License Headers in Project Properties.
 * To change this template file, choose Tools | Templates
 * and open the template in the editor.
 */
package com.voluntrack.dao;
import com.voluntrack.bean.ProgramBean;
import com.voluntrack.util.DBConnection;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Types;
import java.util.ArrayList;
import java.util.List;
/**
 *
 * @author nikmo
 */
public class ProgramDAO {

    // SELECT asas: program + nama kategori + bilangan volunteer APPROVED
    private static final String BASE_SELECT
            = "SELECT p.*, c.category_name, "
            + " (SELECT COUNT(*) FROM applications a WHERE a.program_id = p.program_id AND a.status = 'APPROVED') AS approved_count "
            + "FROM programs p JOIN categories c ON p.category_id = c.category_id ";

    private ProgramBean map(ResultSet rs) throws SQLException {
        ProgramBean p = new ProgramBean();
        p.setProgramId(rs.getInt("program_id"));
        p.setCategoryId(rs.getInt("category_id"));
        p.setCategoryName(rs.getString("category_name"));
        p.setTitle(rs.getString("title"));
        p.setDescription(rs.getString("description"));
        p.setStartDate(rs.getString("start_date"));
        p.setEndDate(rs.getString("end_date"));
        p.setStartTime(rs.getString("start_time"));
        p.setEndTime(rs.getString("end_time"));
        p.setLocation(rs.getString("location"));
        p.setQuota(rs.getInt("quota"));
        p.setVolunteerHours(rs.getInt("volunteer_hours"));
        p.setRegDeadline(rs.getString("reg_deadline"));
        p.setStatus(rs.getString("status"));
        p.setImagePath(rs.getString("image_path"));
        p.setApprovedCount(rs.getInt("approved_count"));
        return p;
    }

    private List<ProgramBean> query(String sql) {
        List<ProgramBean> list = new ArrayList<>();
        try (Connection con = DBConnection.createConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                list.add(map(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    /** READ - semua program (terbaru dulu) */
    public List<ProgramBean> getAll() {
        return query(BASE_SELECT + "ORDER BY p.start_date DESC");
    }

    /** READ - program untuk volunteer (yang belum bermula) */
    public List<ProgramBean> getUpcoming() {
        return query(BASE_SELECT + "WHERE p.end_date >= CURDATE() ORDER BY p.start_date ASC");
    }

    /** Untuk dashboard: 5 program paling ramai peserta */
    public List<ProgramBean> getTopByParticipants() {
        return query(BASE_SELECT + "ORDER BY approved_count DESC, p.start_date DESC LIMIT 5");
    }

    /** READ - satu program */
    public ProgramBean getById(int id) {
        String sql = BASE_SELECT + "WHERE p.program_id = ?";
        try (Connection con = DBConnection.createConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return map(rs);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    // isi parameter yang sama untuk INSERT dan UPDATE (index 1 - 13)
    private void fill(PreparedStatement ps, ProgramBean p) throws SQLException {
        ps.setInt(1, p.getCategoryId());
        ps.setString(2, p.getTitle());
        ps.setString(3, p.getDescription());
        ps.setString(4, p.getStartDate());
        ps.setString(5, p.getEndDate());
        if (p.getStartTime() == null || p.getStartTime().isEmpty()) {
            ps.setNull(6, Types.TIME);
        } else {
            ps.setString(6, p.getStartTime());
        }
        if (p.getEndTime() == null || p.getEndTime().isEmpty()) {
            ps.setNull(7, Types.TIME);
        } else {
            ps.setString(7, p.getEndTime());
        }
        ps.setString(8, p.getLocation());
        ps.setInt(9, p.getQuota());
        ps.setInt(10, p.getVolunteerHours());
        ps.setString(11, p.getRegDeadline());
        ps.setString(12, p.getStatus());
        ps.setString(13, p.getImagePath());
    }

    /** CREATE */
    public boolean insert(ProgramBean p) {
        String sql = "INSERT INTO programs (category_id, title, description, start_date, end_date, start_time, end_time, "
                + "location, quota, volunteer_hours, reg_deadline, status, image_path) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
        try (Connection con = DBConnection.createConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            fill(ps, p);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    /** UPDATE */
    public boolean update(ProgramBean p) {
        String sql = "UPDATE programs SET category_id=?, title=?, description=?, start_date=?, end_date=?, start_time=?, "
                + "end_time=?, location=?, quota=?, volunteer_hours=?, reg_deadline=?, status=?, image_path=? "
                + "WHERE program_id=?";
        try (Connection con = DBConnection.createConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            fill(ps, p);
            ps.setInt(14, p.getProgramId());
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    /** UPDATE - tukar status OPEN / CLOSED sahaja */
    public boolean updateStatus(int id, String status) {
        String sql = "UPDATE programs SET status = ? WHERE program_id = ?";
        try (Connection con = DBConnection.createConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, status);
            ps.setInt(2, id);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    /** DELETE (applications & attendance ikut terpadam - ON DELETE CASCADE) */
    public boolean delete(int id) {
        String sql = "DELETE FROM programs WHERE program_id = ?";
        try (Connection con = DBConnection.createConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, id);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    /** Untuk dashboard - jumlah program */
    public int countAll() {
        String sql = "SELECT COUNT(*) FROM programs";
        try (Connection con = DBConnection.createConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                return rs.getInt(1);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }

    /**
     * Untuk dashboard - program yang perlu perhatian:
     * (a) OPEN dan kuota >= 90% atau deadline dalam 7 hari, atau
     * (b) program sudah tamat tapi ada peserta APPROVED yang belum ditanda kehadiran.
     */
    public List<ProgramBean> getNeedingAttention() {
        String sql = BASE_SELECT
                + "WHERE (p.status = 'OPEN' AND p.end_date >= CURDATE() AND "
                + "       ((SELECT COUNT(*) FROM applications a WHERE a.program_id = p.program_id AND a.status='APPROVED') >= p.quota * 0.9 "
                + "        OR p.reg_deadline <= DATE_ADD(CURDATE(), INTERVAL 7 DAY))) "
                + "   OR (p.end_date < CURDATE() AND EXISTS (SELECT 1 FROM applications a "
                + "        LEFT JOIN attendance t ON t.application_id = a.application_id "
                + "        WHERE a.program_id = p.program_id AND a.status = 'APPROVED' AND t.attendance_id IS NULL)) "
                + "ORDER BY p.start_date ASC LIMIT 5";
        return query(sql);
    }
}