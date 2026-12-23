/*
 * To change this license header, choose License Headers in Project Properties.
 * To change this template file, choose Tools | Templates
 * and open the template in the editor.
 */
package com.voluntrack.controller;

import com.voluntrack.bean.ApplicationBean;
import com.voluntrack.bean.VolunteerBean;
import com.voluntrack.dao.ApplicationDAO;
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
public class MyApplicationServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || !"volunteer".equals(session.getAttribute("role"))) {
            response.sendRedirect("login.jsp");
            return;
        }
        VolunteerBean me = (VolunteerBean) session.getAttribute("volunteer");

        request.setAttribute("applications", new ApplicationDAO().getByVolunteer(me.getVolunteerId()));
        request.getRequestDispatcher("volunteer/my-applications.jsp").forward(request, response);
    }

    // POST action=feedback -> simpan rating & komen
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || !"volunteer".equals(session.getAttribute("role"))) {
            response.sendRedirect("login.jsp");
            return;
        }
        VolunteerBean me = (VolunteerBean) session.getAttribute("volunteer");

        try {
            int appId = Integer.parseInt(request.getParameter("applicationId"));
            int rating = Integer.parseInt(request.getParameter("rating"));
            String comment = request.getParameter("comment");

            ApplicationDAO dao = new ApplicationDAO();
            ApplicationBean app = dao.getById(appId);

            // hanya boleh bagi feedback kalau permohonan sendiri & HADIR
            if (app != null && app.getVolunteerId() == me.getVolunteerId()
                    && "PRESENT".equals(app.getAttendanceStatus())
                    && rating >= 1 && rating <= 5) {
                dao.saveFeedback(appId, me.getVolunteerId(), rating, comment == null ? "" : comment.trim());
                session.setAttribute("flash", "Thank you for your feedback!");
            } else {
                session.setAttribute("flash", "Feedback can only be given after attending the program.");
            }
        } catch (NumberFormatException e) {
            session.setAttribute("flash", "Invalid feedback.");
        }
        response.sendRedirect("MyApplicationServlet");
    }
}

    