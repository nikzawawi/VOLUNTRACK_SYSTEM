/*
 * To change this license header, choose License Headers in Project Properties.
 * To change this template file, choose Tools | Templates
 * and open the template in the editor.
 */
package com.voluntrack.controller;


import com.voluntrack.bean.ProgramBean;
import com.voluntrack.bean.VolunteerBean;
import com.voluntrack.dao.ApplicationDAO;
import com.voluntrack.dao.ProgramDAO;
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
public class ApplyServlet extends HttpServlet {

    // GET ApplyServlet?id=3  -> papar page apply
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || !"volunteer".equals(session.getAttribute("role"))) {
            response.sendRedirect("login.jsp");
            return;
        }
        VolunteerBean me = (VolunteerBean) session.getAttribute("volunteer");

        int programId = parseInt(request.getParameter("id"));
        ProgramBean program = new ProgramDAO().getById(programId);
        if (program == null) {
            response.sendRedirect("ProgramServlet");
            return;
        }

        request.setAttribute("program", program);
        request.setAttribute("profile", new VolunteerDAO().getById(me.getVolunteerId()));
        request.setAttribute("alreadyApplied", new ApplicationDAO().hasApplied(me.getVolunteerId(), programId));
        request.getRequestDispatcher("volunteer/apply.jsp").forward(request, response);
    }

    // POST -> hantar permohonan
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || !"volunteer".equals(session.getAttribute("role"))) {
            response.sendRedirect("login.jsp");
            return;
        }
        VolunteerBean me = (VolunteerBean) session.getAttribute("volunteer");
        int programId = parseInt(request.getParameter("programId"));

        VolunteerDAO volDao = new VolunteerDAO();
        ApplicationDAO appDao = new ApplicationDAO();
        ProgramBean program = new ProgramDAO().getById(programId);

        if (program == null) {
            response.sendRedirect("ProgramServlet");
            return;
        }

        // 1. Kalau volunteer isi form profil kali pertama -> simpan profil dulu
        if ("saveAndApply".equals(request.getParameter("action"))) {
            VolunteerBean v = volDao.getById(me.getVolunteerId());
            Validator.readProfile(request, v);
            String error = Validator.validateProfile(v);
            if (error == null && volDao.emailExists(v.getEmail(), v.getVolunteerId())) {
                error = "This email is already used by another account.";
            }
            if (error == null && volDao.icExists(v.getIcNumber(), v.getVolunteerId())) {
                error = "This IC number is already used by another account.";
            }
            if (error != null) {
                request.setAttribute("error", error);
                request.setAttribute("program", program);
                request.setAttribute("profile", v);
                request.setAttribute("alreadyApplied", false);
                request.getRequestDispatcher("volunteer/apply.jsp").forward(request, response);
                return;
            }
            volDao.updateProfile(v);
        }

        // 2. Semakan sebelum mohon
        VolunteerBean fresh = volDao.getById(me.getVolunteerId());
        session.setAttribute("volunteer", fresh);

        if (!fresh.isProfileComplete()) {
            session.setAttribute("flash", "Please complete your profile first.");
            response.sendRedirect("ApplyServlet?id=" + programId);
            return;
        }
        if (!program.isAvailable()) {
            session.setAttribute("flash", "Sorry, this program is no longer accepting applications.");
            response.sendRedirect("ProgramServlet");
            return;
        }
        if (appDao.hasApplied(me.getVolunteerId(), programId)) {
            session.setAttribute("flash", "You have already applied for this program.");
            response.sendRedirect("MyApplicationServlet");
            return;
        }

        // 3. Simpan permohonan
        if (appDao.apply(me.getVolunteerId(), programId)) {
            session.setAttribute("flash", "Application submitted! Awaiting admin approval.");
        } else {
            session.setAttribute("flash", "Failed to submit application.");
        }
        response.sendRedirect("MyApplicationServlet");
    }

    private int parseInt(String s) {
        try {
            return Integer.parseInt(s);
        } catch (Exception e) {
            return 0;
        }
    }

}
