/*
 * To change this license header, choose License Headers in Project Properties.
 * To change this template file, choose Tools | Templates
 * and open the template in the editor.
 */
package com.voluntrack.controller;

import com.voluntrack.bean.AdminBean;
import com.voluntrack.bean.ApplicationBean;
import com.voluntrack.bean.ProgramBean;
import com.voluntrack.dao.ApplicationDAO;
import com.voluntrack.dao.ProgramDAO;
import com.voluntrack.dao.VolunteerDAO;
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
public class AdminApplicationServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || !"admin".equals(session.getAttribute("role"))) {
            response.sendRedirect("login.jsp");
            return;
        }

        ApplicationDAO appDao = new ApplicationDAO();
        ProgramDAO programDao = new ProgramDAO();

        if ("view".equals(request.getParameter("action"))) {
            ApplicationBean app = appDao.getById(parseInt(request.getParameter("id")));
            if (app == null) {
                response.sendRedirect("AdminApplicationServlet");
                return;
            }
            request.setAttribute("application", app);
            request.setAttribute("volunteer", new VolunteerDAO().getById(app.getVolunteerId()));
            request.setAttribute("program", programDao.getById(app.getProgramId()));
            request.getRequestDispatcher("admin/application-detail.jsp").forward(request, response);
            return;
        }

        int programId = parseInt(request.getParameter("programId"));
        request.setAttribute("applications", appDao.getAll(programId));
        request.setAttribute("programs", programDao.getAll());
        request.setAttribute("selectedProgram", programId);
        request.getRequestDispatcher("admin/applications.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || !"admin".equals(session.getAttribute("role"))) {
            response.sendRedirect("login.jsp");
            return;
        }
        AdminBean admin = (AdminBean) session.getAttribute("admin");

        int id = parseInt(request.getParameter("applicationId"));
        String action = request.getParameter("action");
        ApplicationDAO appDao = new ApplicationDAO();
        ApplicationBean app = appDao.getById(id);

        if (app != null) {
            if ("approve".equals(action)) {
                ProgramBean p = new ProgramDAO().getById(app.getProgramId());
                if (p != null && p.isFull() && !"APPROVED".equals(app.getStatus())) {
                    session.setAttribute("flash", "Cannot approve - program quota is full.");
                } else {
                    appDao.updateStatus(id, "APPROVED", admin.getAdminId());
                    session.setAttribute("flash", "Application " + app.getCode() + " approved.");
                }
            } else if ("reject".equals(action)) {
                appDao.updateStatus(id, "REJECTED", admin.getAdminId());
                session.setAttribute("flash", "Application " + app.getCode() + " rejected.");
            }
        }
        response.sendRedirect("AdminApplicationServlet?action=view&id=" + id);
    }

    private int parseInt(String s) {
        try {
            return Integer.parseInt(s);
        } catch (Exception e) {
            return 0;
        }
    }
}