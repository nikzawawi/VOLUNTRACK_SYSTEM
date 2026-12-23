/*
 * To change this license header, choose License Headers in Project Properties.
 * To change this template file, choose Tools | Templates
 * and open the template in the editor.
 */
package com.voluntrack.dao;
import com.voluntrack.bean.AdminBean;
import com.voluntrack.util.DBConnection;
import com.voluntrack.util.PasswordUtil;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
/**
 *
 * @author nikmo
 */
public class AdminDAO {

    /** Login admin. Return AdminBean kalau betul, null kalau salah. */
    public AdminBean login(String email, String password) {
        String sql = "SELECT * FROM admin WHERE email = ? AND password = ?";
        try (Connection con = DBConnection.createConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, email);
            ps.setString(2, PasswordUtil.hash(password));
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    AdminBean a = new AdminBean();
                    a.setAdminId(rs.getInt("admin_id"));
                    a.setEmail(rs.getString("email"));
                    a.setName(rs.getString("name"));
                    return a;
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }
}