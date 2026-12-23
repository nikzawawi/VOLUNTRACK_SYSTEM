<%-- 
    Document   : applications
    Created on : Dec 12, 2026, 7:33:24 PM
    Author     : nikmo
--%>

<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<%@page import="com.voluntrack.bean.*"%>
<%@page import="com.voluntrack.util.Helper"%>
<%
    if (!"admin".equals(session.getAttribute("role"))) { response.sendRedirect(request.getContextPath() + "/login.jsp"); return; }
    List<ApplicationBean> apps = (List<ApplicationBean>) request.getAttribute("applications");
    if (apps == null) { response.sendRedirect(request.getContextPath() + "/AdminApplicationServlet"); return; }
    List<ProgramBean> programs = (List<ProgramBean>) request.getAttribute("programs");
    int selected = (Integer) request.getAttribute("selectedProgram");
    AdminBean admin = (AdminBean) session.getAttribute("admin");

    int pendingCount = 0;
    for (ApplicationBean a : apps) if ("PENDING".equals(a.getStatus())) pendingCount++;
%>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
  <title>Applications – VolunTrack</title>
  <link rel="stylesheet" href="css/applications.css">
  <style>
    #toast{position:fixed;bottom:24px;left:50%;transform:translate(-50%,90px);background:#0b2a5b;color:#fff;padding:12px 24px;border-radius:30px;transition:.3s;font-weight:600}
    #toast.show{transform:translate(-50%,0)}
  </style>
</head>
<body>
<div class="layout">
  <aside>
    <div class="brand"><i>💙</i>Volun<span>Track</span></div>
    <nav>
      <a href="AdminDashboardServlet">📊 Dashboard</a>
      <a href="AdminProgramServlet">📅 Manage Programs</a>
      <a href="AdminApplicationServlet" class="on">📝 Applications</a>
      <a href="AttendanceServlet">🗓️ Attendance</a>
    </nav>
    <a class="out" href="LogoutServlet">⎋ Logout</a>
  </aside>

  <main>
    <div class="top">
      <h2>Applications</h2>
      <div class="who"><div class="av"><%= Helper.initials(admin.getName()) %></div>
        <div><%= Helper.esc(admin.getName()) %><small>Admin / Staff</small></div></div>
    </div>

    <!-- Tapis ikut program (hantar semula ke servlet) -->
    <form class="flt" action="AdminApplicationServlet" method="get">
      <select name="programId" onchange="this.form.submit()">
        <option value="0">All Programs</option>
        <% for (ProgramBean p : programs) { %>
          <option value="<%= p.getProgramId() %>"<%= p.getProgramId() == selected ? " selected" : "" %>><%= Helper.esc(p.getTitle()) %></option>
        <% } %>
      </select>
      <span style="color:#64748b"><%= pendingCount %> pending</span>
    </form>

    <section class="card">
      <h3>Application Management</h3>
      <div class="tw">
        <table>
          <thead>
            <tr><th>APPLICATION ID</th><th>VOLUNTEER NAME</th><th>PROGRAM</th><th>DATE</th><th>STATUS</th><th>ACTION</th></tr>
          </thead>
          <tbody>
          <% if (apps.isEmpty()) { %>
            <tr><td colspan="6" style="text-align:center;color:#64748b;padding:24px">No applications found.</td></tr>
          <% } %>
          <% for (ApplicationBean a : apps) { %>
            <tr>
              <td><%= a.getCode() %></td>
              <td><b><%= Helper.esc(a.getVolunteerName()) %></b></td>
              <td><div class="program-cell">
                <% if (a.getProgramImage() != null) { %><img src="<%= Helper.esc(a.getProgramImage()) %>" alt=""><% } %>
                <%= Helper.esc(a.getProgramTitle()) %></div></td>
              <td><%= Helper.date(a.getAppliedDate()) %></td>
              <td><span class="badge <%= a.getStatus().toLowerCase() %>"><%= Helper.cap(a.getStatus()) %></span></td>
              <td><a class="btn ghost sm" href="AdminApplicationServlet?action=view&id=<%= a.getApplicationId() %>">View</a></td>
            </tr>
          <% } %>
          </tbody>
        </table>
      </div>
    </section>

    <% String flash = (String) session.getAttribute("flash");
       if (flash != null) { session.removeAttribute("flash"); %>
      <div id="toast" class="show"><%= Helper.esc(flash) %></div>
      <script>setTimeout(function () { document.getElementById('toast').className = ''; }, 2800);</script>
    <% } %>
  </main>
</div>
</body>
</html>