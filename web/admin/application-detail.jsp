<%-- 
    Document   : application-detail
    Created on : Dec 12, 2026, 7:33:54 PM
    Author     : nikmo
--%>

<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="com.voluntrack.bean.*"%>
<%@page import="com.voluntrack.util.Helper"%>
<%
    if (!"admin".equals(session.getAttribute("role"))) { response.sendRedirect(request.getContextPath() + "/login.jsp"); return; }
    ApplicationBean a = (ApplicationBean) request.getAttribute("application");
    if (a == null) { response.sendRedirect(request.getContextPath() + "/AdminApplicationServlet"); return; }
    VolunteerBean v = (VolunteerBean) request.getAttribute("volunteer");
    ProgramBean p = (ProgramBean) request.getAttribute("program");
    AdminBean admin = (AdminBean) session.getAttribute("admin");
    String st = a.getStatus().toLowerCase();
%>
<%!
    // papar "-" kalau kosong
    String show(String s) { return (s == null || s.trim().isEmpty()) ? "-" : Helper.esc(s); }
%>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
  <title>Application <%= a.getCode() %> – VolunTrack</title>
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
    <div class="top" style="margin-bottom:20px">
      <h2>Applications</h2>
      <div class="who"><div class="av"><%= Helper.initials(admin.getName()) %></div>
        <div><%= Helper.esc(admin.getName()) %><small>Admin / Staff</small></div></div>
    </div>

    <div style="display:flex;justify-content:space-between;align-items:center;margin-bottom:20px">
      <a class="btn ghost" href="AdminApplicationServlet" style="padding:6px 12px;font-size:13px">← Back to Applications</a>
      <span class="badge badge-lg <%= st %>"><%= Helper.cap(a.getStatus()) %></span>
    </div>

    <div class="detail-layout">
      <section class="card detail-card">
        <h3>Volunteer Information</h3>
        <div class="profile-summary">
          <% if (v.getProfilePhoto() != null) { %>
            <img src="<%= Helper.esc(v.getProfilePhoto()) %>" alt="Volunteer profile photo" class="profile-photo" style="display:block">
          <% } else { %>
            <div class="av profile-avatar"><%= Helper.initials(v.getFullName()) %></div>
          <% } %>
          <div>
            <strong class="profile-name"><%= Helper.esc(v.getFullName()) %></strong>
            <span class="profile-email"><%= Helper.esc(v.getEmail()) %></span>
          </div>
        </div>
        <div class="detail-fields">
          <div class="detail-item"><span>Phone</span><strong><%= show(v.getPhone()) %></strong></div>
          <div class="detail-item"><span>IC Number</span><strong><%= show(v.getIcNumber()) %></strong></div>
          <div class="detail-item"><span>Gender</span><strong><%= show(v.getGender()) %></strong></div>
          <div class="detail-item"><span>Date of Birth</span><strong><%= Helper.date(v.getDateOfBirth()) %></strong></div>
          <div class="detail-item"><span>Place of Birth</span><strong><%= show(v.getPlaceOfBirth()) %></strong></div>
          <div class="detail-item"><span>Religion</span><strong><%= show(v.getReligion()) %></strong></div>
          <div class="detail-item"><span>Ethnicity</span><strong><%= show(v.getEthnicity()) %></strong></div>
          <div class="detail-item"><span>Blood Type</span><strong><%= show(v.getBloodType()) %></strong></div>
          <div class="detail-item detail-item-wide"><span>Medical / Allergies</span><strong><%= show(v.getMedicalNotes()) %></strong></div>
          <div class="detail-item detail-item-wide"><span>Address</span><strong><%= show(v.getHomeAddress()) %></strong></div>
        </div>
      </section>

      <div class="detail-side">
        <section class="card detail-card">
          <h3>Program Information</h3>
          <% if (p.getImagePath() != null) { %>
            <img class="program-detail-image" src="<%= Helper.esc(p.getImagePath()) %>" alt="" style="display:block">
          <% } %>
          <div class="detail-fields detail-fields-single">
            <div class="detail-item"><span>Program Name</span><strong><%= Helper.esc(p.getTitle()) %></strong></div>
            <div class="detail-item"><span>Program Date</span><strong><%= Helper.date(p.getStartDate()) %></strong></div>
            <div class="detail-item"><span>Location</span><strong><%= Helper.esc(p.getLocation()) %></strong></div>
            <div class="detail-item"><span>Volunteer Hours</span><strong><%= p.getVolunteerHours() %> hours</strong></div>
            <div class="detail-item"><span>Quota</span><strong><%= p.getApprovedCount() %> / <%= p.getQuota() %> approved</strong></div>
          </div>
        </section>

        <section class="card detail-card">
          <h3>Application Information</h3>
          <div class="detail-fields detail-fields-single">
            <div class="detail-item"><span>Application ID</span><strong><%= a.getCode() %></strong></div>
            <div class="detail-item"><span>Submitted Date</span><strong><%= Helper.date(a.getAppliedDate()) %></strong></div>
            <% if (a.getRating() > 0) { %>
              <div class="detail-item"><span>Feedback</span><strong><%= a.getRating() %>/5 – <%= show(a.getFeedbackComment()) %></strong></div>
            <% } %>
          </div>
          <div class="row" style="margin-top:18px">
            <% if (!"APPROVED".equals(a.getStatus())) { %>
              <button class="btn" style="background-color:#16a34a;color:white" type="button" onclick="openModal('approve')">Approve</button>
            <% } %>
            <% if (!"REJECTED".equals(a.getStatus())) { %>
              <button class="btn" style="background-color:#dc2626;color:white" type="button" onclick="openModal('reject')">Reject</button>
            <% } %>
          </div>
        </section>
      </div>
    </div>

    <% String flash = (String) session.getAttribute("flash");
       if (flash != null) { session.removeAttribute("flash"); %>
      <div id="toast" class="show"><%= Helper.esc(flash) %></div>
      <script>setTimeout(function () { document.getElementById('toast').className = ''; }, 2800);</script>
    <% } %>
  </main>
</div>

<!-- Modal sahkan approve / reject -->
<div class="ov" id="actionModal">
  <form class="mdl" action="AdminApplicationServlet" method="post">
    <input type="hidden" name="applicationId" value="<%= a.getApplicationId() %>">
    <input type="hidden" name="action" id="mdlAction">
    <h3 id="mdlTitle">Confirm Action</h3>
    <div style="display:grid;grid-template-columns:80px 1fr;gap:10px;margin-bottom:15px;font-size:14px">
      <span style="color:#64748b">Volunteer</span><strong><%= Helper.esc(v.getFullName()) %></strong>
      <span style="color:#64748b">Program</span><strong><%= Helper.esc(p.getTitle()) %></strong>
    </div>
    <div class="row" style="margin-top:10px">
      <button class="btn" id="mdlBtn" type="submit" style="color:white">Confirm</button>
      <button class="btn ghost" type="button" onclick="document.getElementById('actionModal').classList.remove('show')">Cancel</button>
    </div>
  </form>
</div>
<script>
function openModal(action) {
  document.getElementById('mdlAction').value = action;
  document.getElementById('mdlTitle').textContent = action === 'approve' ? 'Approve Application?' : 'Reject Application?';
  document.getElementById('mdlBtn').style.backgroundColor = action === 'approve' ? '#16a34a' : '#dc2626';
  document.getElementById('actionModal').classList.add('show');
}
</script>
</body>
</html>