<%-- 
    Document   : program-form
    Created on : Dec 12, 2026, 7:32:53 PM
    Author     : nikmo
--%>

<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<%@page import="com.voluntrack.bean.*"%>
<%@page import="com.voluntrack.util.Helper"%>
<%
    if (!"admin".equals(session.getAttribute("role"))) { response.sendRedirect(request.getContextPath() + "/login.jsp"); return; }
    List<CategoryBean> categories = (List<CategoryBean>) request.getAttribute("categories");
    if (categories == null) { response.sendRedirect(request.getContextPath() + "/AdminProgramServlet"); return; }
    List<String> images = (List<String>) request.getAttribute("images");
    ProgramBean p = (ProgramBean) request.getAttribute("program");
    boolean isEdit = p != null && p.getProgramId() > 0;
    if (p == null) {           // nilai default untuk program baru
        p = new ProgramBean();
        p.setStatus("OPEN");
        p.setStartTime("08:00");
        p.setEndTime("12:00");
        p.setQuota(30);
        p.setVolunteerHours(4);
    }
    String error = (String) request.getAttribute("error");
    AdminBean admin = (AdminBean) session.getAttribute("admin");
%>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Program Form – VolunTrack</title>
<link rel="stylesheet" href="css/program-form.css">
</head>
<body>
<div class="layout">
  <aside>
    <div class="brand"><i>💙</i>Volun<span>Track</span></div>
    <nav>
      <a href="AdminDashboardServlet">📊 Dashboard</a>
      <a href="AdminProgramServlet" class="on">📅 Manage Programs</a>
      <a href="AdminApplicationServlet">📝 Applications</a>
      <a href="AttendanceServlet">🗓️ Attendance</a>
    </nav>
    <a class="out" href="LogoutServlet">⎋ Logout</a>
  </aside>
  <main>
    <div class="top"><h2>Add / Edit Program</h2>
      <div class="who"><div class="av"><%= Helper.initials(admin.getName()) %></div>
        <div><%= Helper.esc(admin.getName()) %><small>Admin / Staff</small></div></div>
    </div>

    <section class="card"><h3><%= isEdit ? "Edit Program" : "Add New Program" %></h3>
      <form id="f" action="AdminProgramServlet" method="post" novalidate>
        <input type="hidden" name="action" value="save">
        <input type="hidden" name="programId" value="<%= p.getProgramId() %>">
        <div class="fg">
          <div><label>Program Name *</label><input name="title" id="title" value="<%= Helper.esc(p.getTitle()) %>"></div>
          <div><label>Category *</label>
            <select name="categoryId" id="cat">
              <% for (CategoryBean c : categories) { %>
                <option value="<%= c.getCategoryId() %>"<%= c.getCategoryId() == p.getCategoryId() ? " selected" : "" %>><%= Helper.esc(c.getCategoryName()) %></option>
              <% } %>
            </select></div>
          <div><label>Start Date *</label><input name="startDate" id="sd" type="date" value="<%= Helper.nz(p.getStartDate()) %>"></div>
          <div><label>End Date *</label><input name="endDate" id="ed" type="date" value="<%= Helper.nz(p.getEndDate()) %>"></div>
          <div><label>Registration Deadline *</label><input name="regDeadline" id="dl" type="date" value="<%= Helper.nz(p.getRegDeadline()) %>"></div>
          <div><label>Status *</label>
            <select name="status">
              <option value="OPEN"<%= Helper.sel("OPEN", p.getStatus()) %>>Open</option>
              <option value="CLOSED"<%= Helper.sel("CLOSED", p.getStatus()) %>>Closed</option>
            </select></div>
          <div><label>Start Time</label><input name="startTime" type="time" value="<%= Helper.timeInput(p.getStartTime()) %>"></div>
          <div><label>End Time</label><input name="endTime" type="time" value="<%= Helper.timeInput(p.getEndTime()) %>"></div>
          <div><label>Location *</label><input name="location" id="loc" value="<%= Helper.esc(p.getLocation()) %>"></div>
          <div><label>Participant Quota *</label><input name="quota" id="quota" type="number" min="1" value="<%= p.getQuota() %>"></div>
          <div><label>Volunteer Hours *</label><input name="volunteerHours" id="hrs" type="number" min="1" value="<%= p.getVolunteerHours() %>"></div>
          <div><label>Program Image <small>(from /image folder)</small></label>
            <select name="imagePath" id="imgSel" onchange="preview()">
              <option value="">-- No image --</option>
              <% for (String img : images) { %>
                <option value="<%= Helper.esc(img) %>"<%= Helper.sel(img, p.getImagePath()) %>><%= Helper.esc(img.substring(6)) %></option>
              <% } %>
            </select></div>
        </div>
        <label>Description</label>
        <textarea name="description" rows="3"><%= Helper.esc(p.getDescription()) %></textarea>
        <div class="cell" style="margin-top:12px"><div id="pv" class="img pv"></div></div>

        <div class="err" id="err"><%= Helper.esc(error) %></div>
        <div class="row"><button class="btn" type="submit">Save Program</button>
          <a class="btn ghost" href="AdminProgramServlet">Cancel</a></div>
      </form>
    </section>
  </main>
</div>
<script>
// Preview gambar yang dipilih
function preview() {
  var v = document.getElementById('imgSel').value, pv = document.getElementById('pv');
  pv.innerHTML = v ? '<img src="' + encodeURI(v) + '" alt="" style="width:100%;height:100%;object-fit:cover;border-radius:8px">' : '🖼️';
}
preview();
// Client-side validation (sama dengan storyboard)
document.getElementById('f').addEventListener('submit', function (e) {
  function v(id) { return document.getElementById(id).value.trim(); }
  var msg = !v('title') ? 'Program name is required.'
          : !v('sd') ? 'Please choose the start date.'
          : !v('ed') ? 'Please choose the end date.'
          : v('ed') < v('sd') ? 'End date cannot be before the start date.'
          : !v('dl') ? 'Please set a registration deadline.'
          : v('dl') > v('sd') ? 'Deadline cannot be after the start date.'
          : !v('loc') ? 'Location is required.'
          : !(+v('quota') >= 1 && +v('hrs') >= 1) ? 'Quota and hours must be at least 1.' : '';
  if (msg) { e.preventDefault(); document.getElementById('err').textContent = msg; }
});
</script>
</body>
</html>