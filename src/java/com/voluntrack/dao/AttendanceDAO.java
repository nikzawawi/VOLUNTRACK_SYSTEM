/*
 * To change this license header, choose License Headers in Project Properties.
 * To change this template file, choose Tools | Templates
 * and open the template in the editor.
 */
package com.voluntrack.dao;
import com.voluntrack.bean.AttendanceBean;
import com.voluntrack.util.DBConnection;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.SQLException;
/**
 *
 * @author nikmo
 */
public class AttendanceDAO {

    /**
     * Simpan kehadiran. Kalau rekod sudah ada (application_id UNIQUE),
     * MySQL akan UPDATE rekod tu (ON DUPLICATE KEY UPDATE).
     */
    public boolean save(AttendanceBean t) {
        String sql = "INSERT INTO attendance (application_id, admin_id, attendance_status, attendance_hours, attendance_date) "
                + "VALUES (?, ?, ?, ?, CURDATE()) "
                + "ON DUPLICATE KEY UPDATE admin_id = VALUES(admin_id), attendance_status = VALUES(attendance_status), "
                + "attendance_hours = VALUES(attendance_hours), attendance_date = CURDATE()";
        try (Connection con = DBConnection.createConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, t.getApplicationId());
            ps.setInt(2, t.getAdminId());
            ps.setString(3, t.getAttendanceStatus());
            ps.setInt(4, t.getAttendanceHours());
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    /** Padam rekod kehadiran (bila admin pilih "Not recorded") */
    public boolean delete(int applicationId) {
        String sql = "DELETE FROM attendance WHERE application_id = ?";
        try (Connection con = DBConnection.createConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, applicationId);
            return ps.executeUpdate() >= 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }
}
