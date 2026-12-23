/*
 * To change this license header, choose License Headers in Project Properties.
 * To change this template file, choose Tools | Templates
 * and open the template in the editor.
 */
package com.voluntrack.controller;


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
public class AdminDashboardServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || !"admin".equals(session.getAttribute("role"))) {
            response.sendRedirect("login.jsp");
            return;
        }

        ProgramDAO programDao = new ProgramDAO();
        ApplicationDAO appDao = new ApplicationDAO();

        request.setAttribute("totalVolunteers", new VolunteerDAO().countAll());
        request.setAttribute("totalPrograms", programDao.countAll());
        request.setAttribute("statusCount", appDao.countByStatus());          // Map<String,Integer>
        request.setAttribute("topPrograms", programDao.getTopByParticipants()); // bar chart
        request.setAttribute("pendingList", appDao.getPending(5));
        request.setAttribute("attentionList", programDao.getNeedingAttention());

        request.getRequestDispatcher("admin/dashboard.jsp").forward(request, response);
    }
}