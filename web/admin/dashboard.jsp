<%-- 
    Document   : dashboard
    Created on : Dec 12, 2026, 7:31:48 PM
    Author     : nikmo
--%>

<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.*"%>
<%@page import="com.voluntrack.bean.*"%>
<%@page import="com.voluntrack.util.Helper"%>
<%
    if (!"admin".equals(session.getAttribute("role"))) { response.sendRedirect(request.getContextPath() + "/login.jsp"); return; }
    if (request.getAttribute("statusCount") == null) { response.sendRedirect(request.getContextPath() + "/AdminDashboardServlet"); return; }

    AdminBean admin = (AdminBean) session.getAttribute("admin");
    int totalVolunteers = (Integer) request.getAttribute("totalVolunteers");
    int totalPrograms = (Integer) request.getAttribute("totalPrograms");
    Map<String, Integer> sc = (Map<String, Integer>) request.getAttribute("statusCount");
    List<ProgramBean> topPrograms = (List<ProgramBean>) request.getAttribute("topPrograms");
    List<ApplicationBean> pendingList = (List<ApplicationBean>) request.getAttribute("pendingList");
    List<ProgramBean> attention = (List<ProgramBean>) request.getAttribute("attentionList");

    int approved = sc.get("APPROVED"), pending = sc.get("PENDING"), rejected = sc.get("REJECTED");
    int totalApps = approved + pending + rejected;
    // peratus untuk donut chart
    int pA = totalApps == 0 ? 0 : Math.round(approved * 100f / totalApps);
    int pP = totalApps == 0 ? 0 : Math.round(pending * 100f / totalApps);
    String donut = totalApps == 0 ? "#e2e8f0"
            : "conic-gradient(#16a34a 0 " + pA + "%, #f59e0b " + pA + "% " + (pA + pP) + "%, #dc2626 " + (pA + pP) + "% 100%)";

    int maxCount = 1;   // untuk lebar bar chart
    for (ProgramBean p : topPrograms) maxCount = Math.max(maxCount, p.getApprovedCount());
    String today = Helper.today();
%>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Admin Dashboard – VolunTrack</title>
<link rel="stylesheet" href="css/admin-dashboard.css">
</head>
<body>
<div class="layout">
  <aside>
    <div class="brand"><i>💙</i>Volun<span>Track</span></div>
    <nav>
      <a href="AdminDashboardServlet" class="on">📊 Dashboard</a>
      <a href="AdminProgramServlet">📅 Manage Programs</a>
      <a href="AdminApplicationServlet">📝 Applications</a>
      <a href="AttendanceServlet">🗓️ Attendance</a>
    </nav>
    <a class="out" href="LogoutServlet">⎋ Logout</a>
  </aside>
  <main>
    <div class="top"><h2>Dashboard</h2>
      <div class="who"><div class="av"><%= Helper.initials(admin.getName()) %></div>
        <div><%= Helper.esc(admin.getName()) %><small>Admin / Staff</small></div></div>
    </div>

    <div class="hero">
      <h3>Welcome back, <%= Helper.esc(Helper.firstName(admin.getName())) %>!</h3>
      <p>You have <%= pending %> application(s) waiting for review.</p>
    </div>

    <!-- 3 kad statistik -->
    <div class="stats s3">
      <div class="st"><div class="ic">🎓</div><div><b><%= totalVolunteers %></b><span>Total Volunteers</span></div></div>
      <div class="st"><div class="ic">📅</div><div><b><%= totalPrograms %></b><span>Programs</span></div></div>
      <div class="st"><div class="ic">⏳</div><div><b><%= pending %></b><span>Pending Applications</span></div></div>
    </div>

    <div class="g2">
      <!-- Bar chart -->
      <section class="card"><h3>Participants per Program</h3>
        <% if (topPrograms.isEmpty()) { %><p class="empty">No programs yet.</p><% } %>
        <% for (ProgramBean p : topPrograms) { %>
          <div class="bar">
            <span class="program-label">
              <% if (p.getImagePath() != null) { %><img src="<%= Helper.esc(p.getImagePath()) %>" alt=""><% } %>
              <b><%= Helper.esc(p.getTitle()) %></b></span>
            <i style="width:<%= Math.max(2, p.getApprovedCount() * 100 / maxCount) %>%"></i>
            <em><%= p.getApprovedCount() %></em>
          </div>
        <% } %>
      </section>

      <!-- Donut chart -->
      <section class="card"><h3>Application Status</h3>
        <div class="donut">
          <div class="dn" style="background:<%= donut %>"><b><%= totalApps %></b></div>
          <div class="lg">
            <div><i style="background:#16a34a"></i>Approved: <%= approved %></div>
            <div><i style="background:#f59e0b"></i>Pending: <%= pending %></div>
            <div><i style="background:#dc2626"></i>Rejected: <%= rejected %></div>
          </div>
        </div>
      </section>
    </div>

    <div class="g2">
      <section class="card">
        <div class="row" style="margin:0 0 10px;justify-content:space-between">
          <h3 style="margin:0">Pending Applications – Needs Review</h3><a href="AdminApplicationServlet">View all →</a></div>
        <div class="tw"><table>
          <tr><th>Volunteer</th><th>Program</th><th></th></tr>
          <% if (pendingList.isEmpty()) { %><tr><td colspan="3" class="empty">No pending applications 🎉</td></tr><% } %>
          <% for (ApplicationBean a : pendingList) { %>
          <tr>
            <td><div class="cell"><div class="av"><%= Helper.initials(a.getVolunteerName()) %></div>
              <div><b><%= Helper.esc(a.getVolunteerName()) %></b><small>Applied <%= Helper.date(a.getAppliedDate()) %></small></div></div></td>
            <td><div class="program-cell">
              <% if (a.getProgramImage() != null) { %><img src="<%= Helper.esc(a.getProgramImage()) %>" alt=""><% } %>
              <%= Helper.esc(a.getProgramTitle()) %></div></td>
            <td><a class="btn sm" href="AdminApplicationServlet?action=view&id=<%= a.getApplicationId() %>">Review</a></td>
          </tr>
          <% } %>
        </table></div>
      </section>

      <section class="card">
        <h3>Programs Needing Attention</h3>
        <% if (attention.isEmpty()) { %><p class="empty">Everything looks good.</p><% } %>
        <% for (ProgramBean p : attention) {
             boolean ended = p.getEndDate().compareTo(today) < 0;
             String flag, flagCls;
             if (ended) { flag = "Attendance not marked"; flagCls = "fb"; }
             else if (p.isFull()) { flag = "Quota full"; flagCls = "fr"; }
             else if (p.getFillPercent() >= 90) { flag = "Almost full"; flagCls = "fa"; }
             else { flag = "Closing soon"; flagCls = "fa"; }
        %>
        <div class="att">
          <div class="row">
            <div class="program-cell">
              <% if (p.getImagePath() != null) { %><img src="<%= Helper.esc(p.getImagePath()) %>" alt=""><% } %>
              <div><b><%= Helper.esc(p.getTitle()) %></b>
                <small style="display:block">
                  <%= ended ? "Ended " + Helper.date(p.getEndDate()) + " · " + p.getApprovedCount() + " participants"
                            : p.getApprovedCount() + "/" + p.getQuota() + " volunteers · closes " + Helper.date(p.getRegDeadline()) %>
                </small></div>
            </div>
            <span class="flag <%= flagCls %>"><%= flag %></span>
          </div>
          <% if (ended) { %>
            <a href="AttendanceServlet?programId=<%= p.getProgramId() %>" style="font-size:13px">Mark attendance →</a>
          <% } else { %>
            <div class="prog <%= p.isFull() ? "full" : (p.getFillPercent() >= 90 ? "near" : "") %>"><i style="width:<%= p.getFillPercent() %>%"></i></div>
          <% } %>
        </div>
        <% } %>
      </section>
    </div>
  </main>
</div>
</body>
</html>