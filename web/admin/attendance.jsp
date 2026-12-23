<%-- 
    Document   : attendance
    Created on : Dec 12, 2026, 7:34:35 PM
    Author     : nikmo
--%>

<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<%@page import="com.voluntrack.bean.*"%>
<%@page import="com.voluntrack.util.Helper"%>
<%
    if (!"admin".equals(session.getAttribute("role"))) { response.sendRedirect(request.getContextPath() + "/login.jsp"); return; }
    List<ProgramBean> programs = (List<ProgramBean>) request.getAttribute("programs");
    if (programs == null) { response.sendRedirect(request.getContextPath() + "/AttendanceServlet"); return; }
    ProgramBean selected = (ProgramBean) request.getAttribute("selected");
    List<ApplicationBean> vols = (List<ApplicationBean>) request.getAttribute("volunteers");
    AdminBean admin = (AdminBean) session.getAttribute("admin");
%>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
  <title>Attendance – VolunTrack</title>
  <link rel="stylesheet" href="css/attendance.css">
  <style>
    #attTable { table-layout: fixed; width: 100%; }
    #attTable th, #attTable td { width: 25%; word-wrap: break-word; }
    #attTable th:first-child, #attTable td:first-child { width: 50%; }
  </style>
</head>
<body>
<div class="layout">
  <aside>
    <div class="brand"><i>💙</i>Volun<span>Track</span></div>
    <nav>
      <a href="AdminDashboardServlet">📊 Dashboard</a>
      <a href="AdminProgramServlet">📅 Manage Programs</a>
      <a href="AdminApplicationServlet">📝 Applications</a>
      <a href="AttendanceServlet" class="on">🗓️ Attendance</a>
    </nav>
    <a class="out" href="LogoutServlet">⎋ Logout</a>
  </aside>

  <main>
    <div class="top">
      <h2>Attendance</h2>
      <div class="who"><div class="av"><%= Helper.initials(admin.getName()) %></div>
        <div><%= Helper.esc(admin.getName()) %><small>Admin / Staff</small></div></div>
    </div>

    <!-- Pilih program (GET semula ke servlet) -->
    <form class="flt" action="AttendanceServlet" method="get">
      <% if (selected != null) { %>
      <div class="program-preview">
        <% if (selected.getImagePath() != null) { %><img src="<%= Helper.esc(selected.getImagePath()) %>" alt=""><% } %>
        <strong><%= Helper.esc(selected.getTitle()) %></strong>
      </div>
      <% } %>
      <select name="programId" onchange="this.form.submit()">
        <% for (ProgramBean p : programs) { %>
          <option value="<%= p.getProgramId() %>"<%= selected != null && p.getProgramId() == selected.getProgramId() ? " selected" : "" %>>
            <%= Helper.esc(p.getTitle()) %> (<%= Helper.date(p.getStartDate()) %>)</option>
        <% } %>
      </select>
    </form>

    <section class="card">
      <h3>Attendance Management</h3>
      <form action="AttendanceServlet" method="post">
        <input type="hidden" name="programId" value="<%= selected == null ? 0 : selected.getProgramId() %>">
        <div class="tw">
          <table id="attTable">
            <thead><tr><th>VOLUNTEER NAME</th><th>APPLICATION ID</th><th>ATTENDANCE</th></tr></thead>
            <tbody>
            <% for (ApplicationBean a : vols) {
                 String cur = a.getAttendanceStatus() == null ? "NOT_RECORDED" : a.getAttendanceStatus(); %>
              <tr>
                <td><b><%= Helper.esc(a.getVolunteerName()) %></b></td>
                <td><%= a.getCode() %><input type="hidden" name="appId" value="<%= a.getApplicationId() %>"></td>
                <td>
                  <select class="att-sel" name="att_<%= a.getApplicationId() %>">
                    <option value="NOT_RECORDED"<%= Helper.sel("NOT_RECORDED", cur) %>>Not recorded</option>
                    <option value="PRESENT"<%= Helper.sel("PRESENT", cur) %>>Present</option>
                    <option value="ABSENT"<%= Helper.sel("ABSENT", cur) %>>Absent</option>
                  </select>
                </td>
              </tr>
            <% } %>
            </tbody>
          </table>
          <% if (vols.isEmpty()) { %>
            <div style="padding:20px;color:#64748b;text-align:center">No approved volunteers for this program yet.</div>
          <% } %>
        </div>
        <% if (!vols.isEmpty()) { %>
        <div class="save-row">
          <button class="btn btn-green" type="submit">Save Attendance</button>
          <small>Present = <%= selected.getVolunteerHours() %> volunteer hours recorded.</small>
        </div>
        <% } %>
      </form>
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