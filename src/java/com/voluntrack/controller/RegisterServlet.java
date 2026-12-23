/*
 * To change this license header, choose License Headers in Project Properties.
 * To change this template file, choose Tools | Templates
 * and open the template in the editor.
 */
package com.voluntrack.controller;

import com.voluntrack.bean.VolunteerBean;
import com.voluntrack.dao.VolunteerDAO;
import com.voluntrack.util.Validator;
import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
/**
 *
 * @author nikmo
 */
public class RegisterServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.sendRedirect("register.jsp");
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String fullName = request.getParameter("fullName");
        String icNumber = request.getParameter("icNumber");
        String email = request.getParameter("email");
        String password = request.getParameter("password");
        String confirm = request.getParameter("confirmPassword");
        String terms = request.getParameter("terms");

        VolunteerDAO dao = new VolunteerDAO();
        String error = null;

        // ---------- Server-side validation ----------
        if (Validator.isEmpty(fullName)) {
            error = "Please enter your full name.";
        } else if (!Validator.isIC(icNumber)) {
            error = "IC number must follow the format xxxxxx-xx-xxxx.";
        } else if (!Validator.isEmail(email)) {
            error = "Please enter a valid email.";
        } else if (password == null || password.length() < 8) {
            error = "Password must be at least 8 characters.";
        } else if (!password.equals(confirm)) {
            error = "Passwords do not match.";
        } else if (terms == null) {
            error = "Please accept the terms to continue.";
        } else if (dao.emailExists(email.trim(), 0)) {
            error = "This email is already registered.";
        } else if (dao.icExists(icNumber.trim(), 0)) {
            error = "This IC number is already registered.";
        }

        if (error != null) {
            request.setAttribute("errMessage", error);
            request.getRequestDispatcher("register.jsp").forward(request, response);
            return;
        }

        // ---------- Simpan ke database ----------
        VolunteerBean v = new VolunteerBean();
        v.setFullName(fullName.trim());
        v.setIcNumber(icNumber.trim());
        v.setEmail(email.trim());
        v.setPassword(password);

        if (dao.register(v)) {
            response.sendRedirect("login.jsp?registered=1");
        } else {
            request.setAttribute("errMessage", "Registration failed. Please try again.");
            request.getRequestDispatcher("register.jsp").forward(request, response);
        }
    }
}