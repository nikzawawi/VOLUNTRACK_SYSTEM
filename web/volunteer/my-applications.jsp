<%-- 
    Document   : my-applications
    Created on : Dec 12, 2026, 7:30:10 PM
    Author     : nikmo
--%>

<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<%@page import="com.voluntrack.bean.*"%>
<%@page import="com.voluntrack.util.Helper"%>
<%
    if (!"volunteer".equals(session.getAttribute("role"))) { response.sendRedirect(request.getContextPath() + "/login.jsp"); return; }
    List<ApplicationBean> apps = (List<ApplicationBean>) request.getAttribute("applications");
    if (apps == null) { response.sendRedirect(request.getContextPath() + "/MyApplicationServlet"); return; }
    VolunteerBean me = (VolunteerBean) session.getAttribute("volunteer");

    int pending = 0, approved = 0, rejected = 0;
    for (ApplicationBean a : apps) {
        if ("PENDING".equals(a.getStatus())) pending++;
        else if ("APPROVED".equals(a.getStatus())) approved++;
        else if ("REJECTED".equals(a.getStatus())) rejected++;
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>My Applications – VolunTrack</title>
<link rel="stylesheet" href="css/my-applications.css">
</head>
<body>
<div class="layout">
  <aside>
    <div class="brand"><i>💙</i>Volun<span>Track</span></div>
    <nav>
      <a href="ProgramServlet">🔎 Available Programs</a>
      <a href="MyApplicationServlet" class="on">📋 My Applications</a>
      <a href="ProfileServlet">👤 Profile</a>
    </nav>
    <a class="out" href="LogoutServlet">⎋ Logout</a>
  </aside>
  <main>
    <div class="top">
      <h2>My Applications</h2>
      <div class="who"><div class="av"><%= Helper.initials(me.getFullName()) %></div>
        <div><%= Helper.esc(Helper.firstName(me.getFullName())) %><small>Volunteer</small></div></div>
    </div>

    <div class="tabs" id="tabs">
      <button class="on" data-f="ALL">All (<%= apps.size() %>)</button>
      <button data-f="PENDING">Pending (<%= pending %>)</button>
      <button data-f="APPROVED">Approved (<%= approved %>)</button>
      <button data-f="REJECTED">Rejected (<%= rejected %>)</button>
    </div>

    <section class="card">
      <div class="tw">
        <table>
          <tr><th>Application ID</th><th>Program</th><th>Date Applied</th><th>Status</th><th>Attendance</th><th>Action</th></tr>
          <% if (apps.isEmpty()) { %>
            <tr><td colspan="6" class="empty">No applications yet. <a href="ProgramServlet">Browse programs →</a></td></tr>
          <% } %>
          <% for (ApplicationBean a : apps) {
               String remark = "APPROVED".equals(a.getStatus()) ? "Well done! Welcome to the program."
                             : "REJECTED".equals(a.getStatus()) ? "Your application was rejected. Please try another program."
                             : "Your application is under review.";
          %>
          <tr class="row-app" data-status="<%= a.getStatus() %>">
            <td><%= a.getCode() %></td>
            <td><div class="program-cell">
              <% if (a.getProgramImage() != null) { %><img src="<%= Helper.esc(a.getProgramImage()) %>" alt=""><% } %>
              <b><%= Helper.esc(a.getProgramTitle()) %></b></div></td>
            <td><%= Helper.date(a.getAppliedDate()) %></td>
            <td><span class="pill <%= a.getStatus() %>"><%= Helper.cap(a.getStatus()) %></span></td>
            <td>
              <% if ("PRESENT".equals(a.getAttendanceStatus())) { %><span class="pill APPROVED">Present</span>
              <% } else if ("ABSENT".equals(a.getAttendanceStatus())) { %><span class="pill REJECTED">Absent</span>
              <% } else if ("APPROVED".equals(a.getStatus())) { %>Not marked
              <% } else { %>-<% } %>
            </td>
            <td><div class="acts">
              <button class="btn ghost sm" type="button" onclick="view(this)"
                      data-id="<%= a.getCode() %>" data-prog="<%= Helper.esc(a.getProgramTitle()) %>"
                      data-date="<%= Helper.date(a.getAppliedDate()) %>" data-status="<%= a.getStatus() %>"
                      data-remark="<%= remark %>">View</button>
              <% if ("PRESENT".equals(a.getAttendanceStatus()) && a.getRating() == 0) { %>
                <button class="btn sm" type="button" onclick="fb(this)"
                        data-app="<%= a.getApplicationId() %>" data-prog="<%= Helper.esc(a.getProgramTitle()) %>">Give Feedback</button>
              <% } else if (a.getRating() > 0) {
                   StringBuilder stars = new StringBuilder();
                   for (int i = 0; i < a.getRating(); i++) stars.append("★"); %>
                <span class="stars"><%= stars %></span>
              <% } %>
            </div></td>
          </tr>
          <% } %>
        </table>
      </div>
    </section>

    <!-- Modal: butiran permohonan -->
    <div class="ov" id="vm"><div class="card mdl"><h3>Application Details</h3><dl class="dl" id="vd"></dl>
      <div class="row"><button class="btn ghost" type="button" onclick="document.getElementById('vm').classList.remove('show')">Close</button></div></div></div>

    <!-- Modal: feedback (POST ke MyApplicationServlet) -->
    <div class="ov" id="fm">
      <form class="card mdl" action="MyApplicationServlet" method="post">
        <input type="hidden" name="applicationId" id="fAppId">
        <input type="hidden" name="rating" id="fRating" value="5">
        <h3>Program Feedback</h3>
        <p class="sub" id="ft"></p>
        <div id="st" style="margin:8px 0"></div>
        <label>Comments</label>
        <textarea name="comment" rows="3" placeholder="Share your experience" maxlength="500"></textarea>
        <div class="row"><button class="btn" type="submit">Submit</button>
          <button type="button" class="btn ghost" onclick="document.getElementById('fm').classList.remove('show')">Cancel</button></div>
      </form>
    </div>

    <% String flash = (String) session.getAttribute("flash");
       if (flash != null) { session.removeAttribute("flash"); %>
      <div id="toast" class="show"><%= Helper.esc(flash) %></div>
      <script>setTimeout(function () { document.getElementById('toast').className = ''; }, 2800);</script>
    <% } %>
  </main>
</div>
<script>
// Tab tapis ikut status
document.querySelectorAll('#tabs button').forEach(function (b) {
  b.addEventListener('click', function () {
    document.querySelectorAll('#tabs button').forEach(function (x) { x.classList.remove('on'); });
    b.classList.add('on');
    document.querySelectorAll('.row-app').forEach(function (r) {
      r.style.display = (b.dataset.f === 'ALL' || r.dataset.status === b.dataset.f) ? '' : 'none';
    });
  });
});
// Papar modal butiran (data diambil dari atribut data-* pada butang)
function view(btn) {
  var d = btn.dataset, cap = d.status.charAt(0) + d.status.slice(1).toLowerCase();
  var dl = document.getElementById('vd');
  dl.innerHTML = '';
  [['Application ID', d.id], ['Program', d.prog], ['Submitted', d.date], ['Status', cap], ['Admin Remarks', d.remark]]
    .forEach(function (row) {
      var dt = document.createElement('dt'), dd = document.createElement('dd');
      dt.textContent = row[0]; dd.textContent = row[1];
      dl.appendChild(dt); dl.appendChild(dd);
    });
  document.getElementById('vm').classList.add('show');
}
var rating = 5;
function fb(btn) {
  document.getElementById('fAppId').value = btn.dataset.app;
  document.getElementById('ft').textContent = btn.dataset.prog;
  rating = 5; stars();
  document.getElementById('fm').classList.add('show');
}
function stars() {
  var html = '';
  for (var i = 1; i <= 5; i++) {
    html += '<span class="star ' + (i <= rating ? 'on' : '') + '" onclick="rating=' + i + ';stars()">★</span>';
  }
  document.getElementById('st').innerHTML = html;
  document.getElementById('fRating').value = rating;
}
</script>
</body>
</html>
