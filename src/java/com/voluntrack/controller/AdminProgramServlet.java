/*
 * To change this license header, choose License Headers in Project Properties.
 * To change this template file, choose Tools | Templates
 * and open the template in the editor.
 */
package com.voluntrack.controller;

import com.voluntrack.bean.ProgramBean;
import com.voluntrack.dao.CategoryDAO;
import com.voluntrack.dao.ProgramDAO;
import com.voluntrack.util.Validator;
import java.io.File;
import java.io.IOException;
import java.util.ArrayList;
import java.util.Arrays;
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
public class AdminProgramServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || !"admin".equals(session.getAttribute("role"))) {
            response.sendRedirect("login.jsp");
            return;
        }

        String action = request.getParameter("action");
        ProgramDAO dao = new ProgramDAO();

        if ("new".equals(action) || "edit".equals(action)) {
            ProgramBean p = null;
            if ("edit".equals(action)) {
                p = dao.getById(parseInt(request.getParameter("id")));
            }
            showForm(request, response, p);
            return;
        }

        // default: list
        request.setAttribute("programs", dao.getAll());
        request.setAttribute("categories", new CategoryDAO().getAll());
        request.getRequestDispatcher("admin/programs.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || !"admin".equals(session.getAttribute("role"))) {
            response.sendRedirect("login.jsp");
            return;
        }

        String action = request.getParameter("action");
        ProgramDAO dao = new ProgramDAO();
        int id = parseInt(request.getParameter("programId"));

        if ("delete".equals(action)) {
            session.setAttribute("flash", dao.delete(id) ? "Program deleted." : "Failed to delete program.");
            response.sendRedirect("AdminProgramServlet");
            return;
        }

        if ("status".equals(action)) {
            String status = "CLOSED".equals(request.getParameter("status")) ? "CLOSED" : "OPEN";
            dao.updateStatus(id, status);
            session.setAttribute("flash", "Program is now " + (status.equals("OPEN") ? "Open" : "Closed") + ".");
            response.sendRedirect("AdminProgramServlet");
            return;
        }

        // ---------- action = save ----------
        ProgramBean p = new ProgramBean();
        p.setProgramId(id);
        p.setTitle(trim(request.getParameter("title")));
        p.setCategoryId(parseInt(request.getParameter("categoryId")));
        p.setStartDate(trim(request.getParameter("startDate")));
        p.setEndDate(trim(request.getParameter("endDate")));
        p.setRegDeadline(trim(request.getParameter("regDeadline")));
        p.setStatus("CLOSED".equals(request.getParameter("status")) ? "CLOSED" : "OPEN");
        p.setStartTime(trim(request.getParameter("startTime")));
        p.setEndTime(trim(request.getParameter("endTime")));
        p.setLocation(trim(request.getParameter("location")));
        p.setQuota(parseInt(request.getParameter("quota")));
        p.setVolunteerHours(parseInt(request.getParameter("volunteerHours")));
        p.setDescription(trim(request.getParameter("description")));
        String img = trim(request.getParameter("imagePath"));
        p.setImagePath(img.isEmpty() ? null : img);

        // Server-side validation (sama macam storyboard)
        String error = null;
        if (Validator.isEmpty(p.getTitle())) {
            error = "Program name is required.";
        } else if (p.getCategoryId() <= 0) {
            error = "Please choose a category.";
        } else if (p.getStartDate().isEmpty()) {
            error = "Please choose the start date.";
        } else if (p.getEndDate().isEmpty()) {
            error = "Please choose the end date.";
        } else if (p.getEndDate().compareTo(p.getStartDate()) < 0) {
            error = "End date cannot be before the start date.";
        } else if (p.getRegDeadline().isEmpty()) {
            error = "Please set a registration deadline.";
        } else if (p.getRegDeadline().compareTo(p.getStartDate()) > 0) {
            error = "Deadline cannot be after the start date.";
        } else if (Validator.isEmpty(p.getLocation())) {
            error = "Location is required.";
        } else if (p.getQuota() < 1 || p.getVolunteerHours() < 1) {
            error = "Quota and hours must be at least 1.";
        }

        if (error != null) {
            request.setAttribute("error", error);
            showForm(request, response, p);
            return;
        }

        boolean ok = (id > 0) ? dao.update(p) : dao.insert(p);
        session.setAttribute("flash", ok ? "Program saved." : "Failed to save program.");
        response.sendRedirect("AdminProgramServlet");
    }

    // Papar form tambah / edit
    private void showForm(HttpServletRequest request, HttpServletResponse response, ProgramBean p)
            throws ServletException, IOException {
        request.setAttribute("program", p);
        request.setAttribute("categories", new CategoryDAO().getAll());
        request.setAttribute("images", listImages());
        request.getRequestDispatcher("admin/program-form.jsp").forward(request, response);
    }

    // Senarai gambar dalam folder /image (untuk dropdown pilih gambar)
    private List<String> listImages() {
        List<String> list = new ArrayList<>();
        String path = getServletContext().getRealPath("/image");
        if (path != null) {
            String[] files = new File(path).list();
            if (files != null) {
                Arrays.sort(files);
                for (String f : files) {
                    String lower = f.toLowerCase();
                    if (!lower.startsWith("loginsignup")
                            && (lower.endsWith(".jpg") || lower.endsWith(".jpeg") || lower.endsWith(".png"))) {
                        list.add("image/" + f);
                    }
                }
            }
        }
        return list;
    }

    private int parseInt(String s) {
        try {
            return Integer.parseInt(s);
        } catch (Exception e) {
            return 0;
        }
    }

    private String trim(String s) {
        return s == null ? "" : s.trim();
    }
}