<%-- 
    Document   : programs
    Created on : Dec 12, 2026, 7:28:35 PM
    Author     : nikmo
--%>

<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<%@page import="com.voluntrack.bean.*"%>
<%@page import="com.voluntrack.util.Helper"%>
<%
    // Guard: mesti login sebagai volunteer & datang dari ProgramServlet
    if (!"volunteer".equals(session.getAttribute("role"))) { response.sendRedirect(request.getContextPath() + "/login.jsp"); return; }
    List<ProgramBean> programs = (List<ProgramBean>) request.getAttribute("programs");
    if (programs == null) { response.sendRedirect(request.getContextPath() + "/ProgramServlet"); return; }
    List<CategoryBean> categories = (List<CategoryBean>) request.getAttribute("categories");
    VolunteerBean me = (VolunteerBean) session.getAttribute("volunteer");
%>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Available Programs – VolunTrack</title>
<link rel="stylesheet" href="css/available-programs.css">
</head>
<body>
<div class="layout">
  <aside>
    <div class="brand"><i>💙</i>Volun<span>Track</span></div>
    <nav>
      <a href="ProgramServlet" class="on">🔎 Available Programs</a>
      <a href="MyApplicationServlet">📋 My Applications</a>
      <a href="ProfileServlet">👤 Profile</a>
    </nav>
    <a class="out" href="LogoutServlet">⎋ Logout</a>
  </aside>
  <main>
    <div class="top">
      <h2>Available Programs</h2>
      <div class="who"><div class="av"><%= Helper.initials(me.getFullName()) %></div>
        <div><%= Helper.esc(Helper.firstName(me.getFullName())) %><small>Volunteer</small></div></div>
    </div>

    <div class="fl">
      <input id="q" placeholder="🔍 Search programs..." oninput="filt()">
      <select id="c" onchange="filt()">
        <option value="">All Categories</option>
        <% for (CategoryBean c : categories) { %>
          <option><%= Helper.esc(c.getCategoryName()) %></option>
        <% } %>
      </select>
    </div>

    <h3 style="margin-bottom:14px">Available Volunteer Programs</h3>
    <div class="cards" id="cards">
      <% for (ProgramBean p : programs) {
           boolean open = p.isAvailable();
           String label = open ? "Open" : (p.isFull() && "OPEN".equals(p.getStatus()) ? "Fully Booked" : "Closed");
      %>
      <div class="card pc" data-title="<%= Helper.esc(p.getTitle().toLowerCase()) %>" data-cat="<%= Helper.esc(p.getCategoryName()) %>">
        <div class="img cv c-<%= p.getCategoryName() %>">
          <% if (p.getImagePath() != null) { %>
            <img src="<%= Helper.esc(p.getImagePath()) %>" alt="<%= Helper.esc(p.getTitle()) %>">
          <% } else { %><%= Helper.icon(p.getCategoryName()) %><% } %>
        </div>
        <span class="chip"><%= Helper.esc(p.getCategoryName()) %></span>
        <div class="pb">
          <h3><%= Helper.esc(p.getTitle()) %></h3>
          <small>📅 <%= Helper.date(p.getStartDate()) %><%= p.getEndDate().equals(p.getStartDate()) ? "" : " – " + Helper.date(p.getEndDate()) %></small>
          <small>📍 <%= Helper.esc(p.getLocation()) %></small>
          <small>👥 <%= p.getSlotsLeft() %> slots left · ⏱️ <%= p.getVolunteerHours() %> hours</small>
          <span class="pill <%= open ? "OPEN" : "CLOSED" %>" style="align-self:flex-start"><%= label %></span>
          <% if (open) { %>
            <a class="btn" href="ApplyServlet?id=<%= p.getProgramId() %>" style="text-align:center">Apply Now</a>
          <% } else { %>
            <button class="btn" disabled>Not Available</button>
          <% } %>
        </div>
      </div>
      <% } %>
    </div>
    <div class="card empty" id="none" style="<%= programs.isEmpty() ? "" : "display:none" %>">No programs found.</div>

    <% String flash = (String) session.getAttribute("flash");
       if (flash != null) { session.removeAttribute("flash"); %>
      <div id="toast" class="show"><%= Helper.esc(flash) %></div>
      <script>setTimeout(function () { document.getElementById('toast').className = ''; }, 2800);</script>
    <% } %>
  </main>
</div>
<script>
// Tapis kad program ikut carian & kategori (client-side)
function filt() {
  var q = document.getElementById('q').value.toLowerCase(), c = document.getElementById('c').value, n = 0;
  document.querySelectorAll('#cards .pc').forEach(function (card) {
    var ok = card.dataset.title.indexOf(q) >= 0 && (!c || card.dataset.cat === c);
    card.style.display = ok ? '' : 'none';
    if (ok) n++;
  });
  document.getElementById('none').style.display = n ? 'none' : 'block';
}
</script>
</body>
</html>