<%-- 
    Document   : programs
    Created on : Dec 12, 2026, 7:32:23 PM
    Author     : nikmo
--%>

<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<%@page import="com.voluntrack.bean.*"%>
<%@page import="com.voluntrack.util.Helper"%>
<%
    if (!"admin".equals(session.getAttribute("role"))) { response.sendRedirect(request.getContextPath() + "/login.jsp"); return; }
    List<ProgramBean> programs = (List<ProgramBean>) request.getAttribute("programs");
    if (programs == null) { response.sendRedirect(request.getContextPath() + "/AdminProgramServlet"); return; }
    List<CategoryBean> categories = (List<CategoryBean>) request.getAttribute("categories");
    AdminBean admin = (AdminBean) session.getAttribute("admin");
%>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Manage Programs – VolunTrack</title>
<link rel="stylesheet" href="css/manage-programs.css">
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
    <div class="top"><h2>Manage Programs</h2>
      <div class="who"><div class="av"><%= Helper.initials(admin.getName()) %></div>
        <div><%= Helper.esc(admin.getName()) %><small>Admin / Staff</small></div></div>
    </div>

    <div class="fl">
      <input id="q" placeholder="🔍 Search programs..." oninput="filt()">
      <select id="fc" onchange="filt()">
        <option value="">All Categories</option>
        <% for (CategoryBean c : categories) { %><option><%= Helper.esc(c.getCategoryName()) %></option><% } %>
      </select>
      <select id="fs" onchange="filt()">
        <option value="">All Status</option><option value="OPEN">Open</option><option value="CLOSED">Closed</option>
      </select>
      <a class="btn" href="AdminProgramServlet?action=new">+ Add New Program</a>
    </div>

    <section class="card"><div class="tw">
      <table id="tb">
        <tr><th>Program</th><th>Category</th><th>Start Date</th><th>End Date</th><th>Location</th><th>Quota</th><th>Status</th><th>Actions</th></tr>
        <% for (ProgramBean p : programs) { %>
        <tr data-cat="<%= Helper.esc(p.getCategoryName()) %>" data-st="<%= p.getStatus() %>">
          <td><div class="cell">
            <div class="img c-<%= p.getCategoryName() %>">
              <% if (p.getImagePath() != null) { %><img src="<%= Helper.esc(p.getImagePath()) %>" alt="" style="width:100%;height:100%;object-fit:cover;border-radius:8px"><% } else { %><%= Helper.icon(p.getCategoryName()) %><% } %>
            </div>
            <b><%= Helper.esc(p.getTitle()) %></b></div></td>
          <td><%= Helper.esc(p.getCategoryName()) %></td>
          <td><%= Helper.date(p.getStartDate()) %></td>
          <td><%= Helper.date(p.getEndDate()) %></td>
          <td><%= Helper.esc(p.getLocation()) %></td>
          <td><%= p.getApprovedCount() %>/<%= p.getQuota() %></td>
          <td>
            <!-- Tukar status: bila pilih, form terus submit -->
            <form action="AdminProgramServlet" method="post" style="margin:0">
              <input type="hidden" name="action" value="status">
              <input type="hidden" name="programId" value="<%= p.getProgramId() %>">
              <select name="status" class="stsel <%= p.getStatus() %>" onchange="this.form.submit()">
                <option value="OPEN"<%= Helper.sel("OPEN", p.getStatus()) %>>Open</option>
                <option value="CLOSED"<%= Helper.sel("CLOSED", p.getStatus()) %>>Closed</option>
              </select>
            </form>
          </td>
          <td><div class="acts">
            <a class="btn ghost sm" href="AdminProgramServlet?action=edit&id=<%= p.getProgramId() %>">Edit</a>
            <button class="btn red sm" type="button" data-id="<%= p.getProgramId() %>"
                    data-title="<%= Helper.esc(p.getTitle()) %>" onclick="askDel(this)">Delete</button>
          </div></td>
        </tr>
        <% } %>
      </table>
      <div class="empty" id="none" style="<%= programs.isEmpty() ? "" : "display:none" %>">No programs found.</div>
    </div></section>

    <!-- Modal padam -->
    <div class="ov" id="dm"><div class="card mdl">
      <h3>Delete Program</h3><p id="dt"></p>
      <p style="color:var(--m);margin-top:6px">All applications for this program will also be deleted.</p>
      <form action="AdminProgramServlet" method="post" class="row">
        <input type="hidden" name="action" value="delete">
        <input type="hidden" name="programId" id="delId">
        <button class="btn red" type="submit">Delete</button>
        <button class="btn ghost" type="button" onclick="document.getElementById('dm').classList.remove('show')">Cancel</button>
      </form>
    </div></div>

    <% String flash = (String) session.getAttribute("flash");
       if (flash != null) { session.removeAttribute("flash"); %>
      <div id="toast" class="show"><%= Helper.esc(flash) %></div>
      <script>setTimeout(function () { document.getElementById('toast').className = ''; }, 2800);</script>
    <% } %>
  </main>
</div>
<script>
function filt() {
  var q = document.getElementById('q').value.toLowerCase(), c = document.getElementById('fc').value,
      s = document.getElementById('fs').value, n = 0;
  document.querySelectorAll('#tb tr[data-cat]').forEach(function (r) {
    var ok = r.textContent.toLowerCase().indexOf(q) >= 0 && (!c || r.dataset.cat === c) && (!s || r.dataset.st === s);
    r.style.display = ok ? '' : 'none';
    if (ok) n++;
  });
  document.getElementById('none').style.display = n ? 'none' : 'block';
}
function askDel(btn) {
  document.getElementById('delId').value = btn.dataset.id;
  document.getElementById('dt').textContent = 'Delete "' + btn.dataset.title + '"?';
  document.getElementById('dm').classList.add('show');
}
</script>
</body>
</html>