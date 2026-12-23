/*
 * To change this license header, choose License Headers in Project Properties.
 * To change this template file, choose Tools | Templates
 * and open the template in the editor.
 */
package com.voluntrack.controller;


import com.voluntrack.bean.AdminBean;
import com.voluntrack.bean.AttendanceBean;
import com.voluntrack.bean.ProgramBean;
import com.voluntrack.dao.ApplicationDAO;
import com.voluntrack.dao.AttendanceDAO;
import com.voluntrack.dao.ProgramDAO;
import java.io.IOException;
import java.util.List;
import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
/**
 *
 * @author nikmo
 */
public class AttendanceServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || !"admin".equals(session.getAttribute("role"))) {
            response.sendRedirect("login.jsp");
            return;
        }

        ProgramDAO programDao = new ProgramDAO();
        List<ProgramBean> programs = programDao.getAll();

        int programId = parseInt(request.getParameter("programId"));
        if (programId == 0 && !programs.isEmpty()) {
            programId = programs.get(0).getProgramId();   // default: program pertama
        }

        request.setAttribute("programs", programs);
        request.setAttribute("selected", programDao.getById(programId));
        request.setAttribute("volunteers", new ApplicationDAO().getApprovedByProgram(programId));
        request.getRequestDispatcher("admin/attendance.jsp").forward(request, response);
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

        int programId = parseInt(request.getParameter("programId"));
        ProgramBean program = new ProgramDAO().getById(programId);
        String[] appIds = request.getParameterValues("appId");   // hidden input setiap baris
        AttendanceDAO dao = new AttendanceDAO();

        if (program != null && appIds != null) {
            for (String s : appIds) {
                int appId = parseInt(s);
                String status = request.getParameter("att_" + appId);   // PRESENT / ABSENT / NOT_RECORDED
                if ("PRESENT".equals(status) || "ABSENT".equals(status)) {
                    AttendanceBean t = new AttendanceBean();
                    t.setApplicationId(appId);
                    t.setAdminId(admin.getAdminId());
                    t.setAttendanceStatus(status);
                    t.setAttendanceHours("PRESENT".equals(status) ? program.getVolunteerHours() : 0);
                    dao.save(t);
                } else {
                    dao.delete(appId);
                }
            }
            session.setAttribute("flash", "Attendance saved successfully!");
        }
        response.sendRedirect("AttendanceServlet?programId=" + programId);
    }

    private int parseInt(String s) {
        try {
            return Integer.parseInt(s);
        } catch (Exception e) {
            return 0;
        }
    }
}