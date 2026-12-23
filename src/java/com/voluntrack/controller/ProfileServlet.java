/*
 * To change this license header, choose License Headers in Project Properties.
 * To change this template file, choose Tools | Templates
 * and open the template in the editor.
 */
package com.voluntrack.controller;

import com.voluntrack.bean.VolunteerBean;
import com.voluntrack.dao.VolunteerDAO;
import com.voluntrack.util.Validator;
import java.io.File;
import java.io.IOException;
import java.io.InputStream;
import java.nio.file.Files;
import java.nio.file.Paths;
import java.nio.file.StandardCopyOption;
import javax.servlet.ServletException;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import javax.servlet.http.Part;

/**
 *
 * @author nikmo
 */
public class ProfileServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || !"volunteer".equals(session.getAttribute("role"))) {
            response.sendRedirect("login.jsp");
            return;
        }
        VolunteerBean me = (VolunteerBean) session.getAttribute("volunteer");

        request.setAttribute("profile", new VolunteerDAO().getById(me.getVolunteerId()));
        request.getRequestDispatcher("volunteer/profile.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || !"volunteer".equals(session.getAttribute("role"))) {
            response.sendRedirect("login.jsp");
            return;
        }
        VolunteerBean me = (VolunteerBean) session.getAttribute("volunteer");
        VolunteerDAO dao = new VolunteerDAO();
        String action = request.getParameter("action");

        // ---------------- TUKAR PASSWORD ----------------
        if ("password".equals(action)) {
            String oldPass = request.getParameter("currentPassword");
            String newPass = request.getParameter("newPassword");
            String confirm = request.getParameter("confirmPassword");

            if (newPass == null || newPass.length() < 8) {
                session.setAttribute("flash", "New password must be at least 8 characters.");
            } else if (!newPass.equals(confirm)) {
                session.setAttribute("flash", "New passwords do not match.");
            } else if (dao.changePassword(me.getVolunteerId(), oldPass == null ? "" : oldPass, newPass)) {
                session.setAttribute("flash", "Password updated successfully.");
            } else {
                session.setAttribute("flash", "Current password is incorrect.");
            }
            response.sendRedirect("ProfileServlet");
            return;
        }

        // ---------------- KEMASKINI PROFIL ----------------
        VolunteerBean v = dao.getById(me.getVolunteerId());
        Validator.readProfile(request, v);

        String error = Validator.validateProfile(v);
        if (error == null && dao.emailExists(v.getEmail(), v.getVolunteerId())) {
            error = "This email is already used by another account.";
        }
        if (error == null && dao.icExists(v.getIcNumber(), v.getVolunteerId())) {
            error = "This IC number is already used by another account.";
        }

        // Semak gambar (optional)
        Part photo = request.getPart("photo");
        boolean hasPhoto = photo != null && photo.getSize() > 0;
        String ext = "";
        if (error == null && hasPhoto) {
            String type = photo.getContentType();
            if ("image/jpeg".equals(type)) {
                ext = ".jpg";
            } else if ("image/png".equals(type)) {
                ext = ".png";
            } else {
                error = "Profile picture must be a JPG or PNG file.";
            }
        }

        if (error != null) {
            request.setAttribute("error", error);
            request.setAttribute("profile", v);
            request.getRequestDispatcher("volunteer/profile.jsp").forward(request, response);
            return;
        }

        dao.updateProfile(v);

        // Simpan gambar dalam folder /uploads dalam projek yang sedang berjalan
        if (hasPhoto) {
            String folder = getServletContext().getRealPath("/uploads");
            new File(folder).mkdirs();
            String fileName = "vol_" + v.getVolunteerId() + "_" + System.currentTimeMillis() + ext;
                        try (InputStream in = photo.getInputStream()) {
                Files.copy(in, Paths.get(folder, fileName), StandardCopyOption.REPLACE_EXISTING);
            }
            dao.updatePhoto(v.getVolunteerId(), "uploads/" + fileName);
        }

        session.setAttribute("volunteer", dao.getById(v.getVolunteerId()));   // refresh session
        session.setAttribute("flash", "Profile saved successfully.");
        response.sendRedirect("ProfileServlet");
    }
}
