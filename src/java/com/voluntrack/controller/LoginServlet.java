/*
 * To change this license header, choose License Headers in Project Properties.
 * To change this template file, choose Tools | Templates
 * and open the template in the editor.
 */
package com.voluntrack.controller;

import com.voluntrack.bean.AdminBean;
import com.voluntrack.bean.VolunteerBean;
import com.voluntrack.dao.AdminDAO;
import com.voluntrack.dao.VolunteerDAO;
import com.voluntrack.util.Validator;
import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
/**
 *
 * @author nikmo
 */
public class LoginServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.sendRedirect("login.jsp");
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String email = request.getParameter("email");
        String password = request.getParameter("password");
        String role = request.getParameter("role");   // "volunteer" atau "admin"

        // 1. Validation
        if (!Validator.isEmail(email) || Validator.isEmpty(password)) {
            request.setAttribute("errMessage", "Please enter a valid email and password.");
            request.getRequestDispatcher("login.jsp").forward(request, response);
            return;
        }

        // 2. Buang session lama, buat session baru
        HttpSession old = request.getSession(false);
        if (old != null) {
            old.invalidate();
        }

        if ("admin".equals(role)) {
            AdminBean admin = new AdminDAO().login(email.trim(), password);
            if (admin != null) {
                HttpSession session = request.getSession(true);
                session.setAttribute("admin", admin);
                session.setAttribute("role", "admin");
                session.setMaxInactiveInterval(30 * 60);   // 30 minit
                response.sendRedirect("AdminDashboardServlet");
                return;
            }
        } else {
            VolunteerBean vol = new VolunteerDAO().login(email.trim(), password);
            if (vol != null) {
                HttpSession session = request.getSession(true);
                session.setAttribute("volunteer", vol);
                session.setAttribute("role", "volunteer");
                session.setMaxInactiveInterval(30 * 60);
                response.sendRedirect("ProgramServlet");
                return;
            }
        }

        // 3. Gagal login
        request.setAttribute("errMessage", "Invalid email or password.");
        request.getRequestDispatcher("login.jsp").forward(request, response);
    }
}