/*
 * To change this license header, choose License Headers in Project Properties.
 * To change this template file, choose Tools | Templates
 * and open the template in the editor.
 */
package com.voluntrack.dao;
import com.voluntrack.bean.VolunteerBean;
import com.voluntrack.util.DBConnection;
import com.voluntrack.util.PasswordUtil;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Types;
/**
 *
 * @author nikmo
 */
public class VolunteerDAO {

    // Tukar ResultSet (satu baris) kepada VolunteerBean
    private VolunteerBean map(ResultSet rs) throws SQLException {
        VolunteerBean v = new VolunteerBean();
        v.setVolunteerId(rs.getInt("volunteer_id"));
        v.setFullName(rs.getString("full_name"));
        v.setIcNumber(rs.getString("ic_number"));
        v.setEmail(rs.getString("email"));
        v.setGender(rs.getString("gender"));
        v.setDateOfBirth(rs.getString("date_of_birth"));
        v.setPlaceOfBirth(rs.getString("place_of_birth"));
        v.setReligion(rs.getString("religion"));
        v.setEthnicity(rs.getString("ethnicity"));
        v.setBloodType(rs.getString("blood_type"));
        v.setMedicalNotes(rs.getString("medical_notes"));
        v.setHomeAddress(rs.getString("home_address"));
        v.setPhone(rs.getString("phone"));
        v.setProfilePhoto(rs.getString("profile_photo"));
        return v;
    }

    // String kosong -> NULL dalam database
    private void setNullable(PreparedStatement ps, int index, String value) throws SQLException {
        if (value == null || value.trim().isEmpty()) {
            ps.setNull(index, Types.VARCHAR);
        } else {
            ps.setString(index, value.trim());
        }
    }

    /** Login volunteer */
    public VolunteerBean login(String email, String password) {
        String sql = "SELECT * FROM volunteers WHERE email = ? AND password = ?";
        try (Connection con = DBConnection.createConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, email);
            ps.setString(2, PasswordUtil.hash(password));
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

    /** CREATE - daftar volunteer baru */
    public boolean register(VolunteerBean v) {
        String sql = "INSERT INTO volunteers (full_name, ic_number, email, password) VALUES (?, ?, ?, ?)";
        try (Connection con = DBConnection.createConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, v.getFullName());
            ps.setString(2, v.getIcNumber());
            ps.setString(3, v.getEmail());
            ps.setString(4, PasswordUtil.hash(v.getPassword()));
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    /** Semak email sudah wujud (excludeId = id sendiri masa update, 0 masa register) */
    public boolean emailExists(String email, int excludeId) {
        return exists("SELECT 1 FROM volunteers WHERE email = ? AND volunteer_id <> ?", email, excludeId);
    }

    /** Semak IC sudah wujud */
    public boolean icExists(String ic, int excludeId) {
        return exists("SELECT 1 FROM volunteers WHERE ic_number = ? AND volunteer_id <> ?", ic, excludeId);
    }

    private boolean exists(String sql, String value, int excludeId) {
        try (Connection con = DBConnection.createConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, value);
            ps.setInt(2, excludeId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    /** READ - satu volunteer ikut ID */
    public VolunteerBean getById(int id) {
        String sql = "SELECT * FROM volunteers WHERE volunteer_id = ?";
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

    /** UPDATE - kemaskini profil */
    public boolean updateProfile(VolunteerBean v) {
        String sql = "UPDATE volunteers SET full_name=?, ic_number=?, email=?, gender=?, date_of_birth=?, "
                + "place_of_birth=?, religion=?, ethnicity=?, blood_type=?, medical_notes=?, home_address=?, phone=? "
                + "WHERE volunteer_id=?";
        try (Connection con = DBConnection.createConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, v.getFullName());
            ps.setString(2, v.getIcNumber());
            ps.setString(3, v.getEmail());
            setNullable(ps, 4, v.getGender());
            setNullable(ps, 5, v.getDateOfBirth());
            setNullable(ps, 6, v.getPlaceOfBirth());
            setNullable(ps, 7, v.getReligion());
            setNullable(ps, 8, v.getEthnicity());
            setNullable(ps, 9, v.getBloodType());
            setNullable(ps, 10, v.getMedicalNotes());
            setNullable(ps, 11, v.getHomeAddress());
            setNullable(ps, 12, v.getPhone());
            ps.setInt(13, v.getVolunteerId());
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    /** UPDATE - simpan nama fail gambar profil */
    public boolean updatePhoto(int id, String path) {
        String sql = "UPDATE volunteers SET profile_photo = ? WHERE volunteer_id = ?";
        try (Connection con = DBConnection.createConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, path);
            ps.setInt(2, id);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    /** UPDATE - tukar password (semak password lama dulu) */
    public boolean changePassword(int id, String oldPass, String newPass) {
        String sql = "UPDATE volunteers SET password = ? WHERE volunteer_id = ? AND password = ?";
        try (Connection con = DBConnection.createConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, PasswordUtil.hash(newPass));
            ps.setInt(2, id);
            ps.setString(3, PasswordUtil.hash(oldPass));
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    /** Untuk dashboard - jumlah volunteer */
    public int countAll() {
        String sql = "SELECT COUNT(*) FROM volunteers";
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
}
