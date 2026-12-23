<%-- 
    Document   : profile
    Created on : Dec 12, 2026, 7:31:04 PM
    Author     : nikmo
--%>

<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="com.voluntrack.bean.*"%>
<%@page import="com.voluntrack.util.Helper"%>
<%!
    String opts(String[] list, String current) {
        StringBuilder sb = new StringBuilder("<option value=\"\">-- Select --</option>");
        for (String s : list) {
            sb.append("<option").append(Helper.sel(s, current)).append(">").append(s).append("</option>");
        }
        return sb.toString();
    }
%>
<%
    if (!"volunteer".equals(session.getAttribute("role"))) { response.sendRedirect(request.getContextPath() + "/login.jsp"); return; }
    VolunteerBean v = (VolunteerBean) request.getAttribute("profile");
    if (v == null) { response.sendRedirect(request.getContextPath() + "/ProfileServlet"); return; }
    String error = (String) request.getAttribute("error");
    VolunteerBean me = (VolunteerBean) session.getAttribute("volunteer");
    int filled = v.getRequiredFilled();
%>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>My Profile – VolunTrack</title>
  <link rel="stylesheet" href="css/volunteer-profile.css">
</head>
<body>
<div class="layout">
  <aside>
    <div class="brand"><i>💙</i>Volun<span>Track</span></div>
    <nav>
      <a href="ProgramServlet">🔎 Available Programs</a>
      <a href="MyApplicationServlet">📋 My Applications</a>
      <a href="ProfileServlet" class="on">👤 Profile</a>
    </nav>
    <a class="out" href="LogoutServlet">⎋ Logout</a>
  </aside>
  <main>
    <div class="top">
      <div><h2>My Profile</h2><p class="page-sub">Fill in your details once. They are reused automatically every time you apply for a program.</p></div>
      <div class="who"><div class="av"><%= Helper.initials(me.getFullName()) %></div>
        <div><%= Helper.esc(Helper.firstName(me.getFullName())) %><small>Volunteer</small></div></div>
    </div>

    <section class="card done <%= filled == 7 ? "" : "warn" %>">
      <div class="cell">
        <div class="av lg"><%= Helper.initials(v.getFullName()) %></div>
        <div style="flex:1">
          <h3 style="margin:0"><%= Helper.esc(v.getFullName()) %></h3>
          <small><%= Helper.esc(v.getEmail()) %></small>
          <div class="meter"><i style="width:<%= Math.round(filled * 100f / 7) %>%"></i></div>
          <small><%= filled == 7 ? "Profile complete" : "Profile incomplete" %> – <%= filled %> of 7 required fields filled</small>
        </div>
      </div>
    </section>

    <!-- enctype multipart sebab ada upload gambar -->
    <form id="pf" class="card" action="ProfileServlet" method="post" enctype="multipart/form-data" novalidate>
      <input type="hidden" name="action" value="update">
      <h3>Personal Information</h3>
      <div class="pg">
        <div class="full"><label class="req">Full Name (as per IC)</label><input name="fullName" id="fullName" value="<%= Helper.esc(v.getFullName()) %>"></div>
        <div><label class="req">IC Number</label><input name="icNumber" id="ic" placeholder="xxxxxx-xx-xxxx" maxlength="14" value="<%= Helper.esc(v.getIcNumber()) %>"></div>
        <div><label class="req">Gender</label><select name="gender" id="gender"><%= opts(new String[]{"Male","Female"}, v.getGender()) %></select></div>
        <div><label class="req">Date of Birth</label><input name="dateOfBirth" id="dob" type="date" value="<%= Helper.nz(v.getDateOfBirth()) %>"></div>
        <div><label>Place of Birth</label><input name="placeOfBirth" value="<%= Helper.esc(v.getPlaceOfBirth()) %>"></div>
        <div><label class="req">Religion</label><select name="religion" id="religion"><%= opts(new String[]{"Islam","Christianity","Buddhism","Hinduism","Sikhism","Other"}, v.getReligion()) %></select></div>
        <div><label>Ethnicity</label><select name="ethnicity"><%= opts(new String[]{"Malay","Chinese","Indian","Bumiputera Sabah","Bumiputera Sarawak","Orang Asli","Other"}, v.getEthnicity()) %></select></div>
        <div><label>Blood Type</label><select name="bloodType"><%= opts(new String[]{"A+","A-","B+","B-","AB+","AB-","O+","O-","Unknown"}, v.getBloodType()) %></select></div>
        <div><label>Medical Conditions / Allergies</label><input name="medicalNotes" placeholder="If none, leave blank" value="<%= Helper.esc(v.getMedicalNotes()) %>"></div>
        <div class="full"><label>Home Address</label><textarea name="homeAddress" rows="3"><%= Helper.esc(v.getHomeAddress()) %></textarea></div>
        <div><label class="req">Mobile Phone No.</label><input name="phone" id="phone" placeholder="01x-xxxxxxxx" value="<%= Helper.esc(v.getPhone()) %>"></div>
        <div><label class="req">Email Address</label><input name="email" id="email" type="email" value="<%= Helper.esc(v.getEmail()) %>"></div>
      </div>

      <div class="divider">Profile Picture</div>
      <div class="pic">
        <div class="pic-box" id="picBox">
          <% if (v.getProfilePhoto() != null) { %>
            <img id="picImg" src="<%= Helper.esc(v.getProfilePhoto()) %>" alt="Profile picture">
          <% } else { %>
            <span>👤</span><img id="picImg" alt="Profile picture" hidden>
          <% } %>
        </div>
        <div><b>Upload Picture</b><p class="hintp">Format: JPG, PNG. Maximum size: 5 MB.</p>
          <input type="file" name="photo" id="picInput" accept="image/png, image/jpeg"></div>
      </div>

      <div class="err" id="err"><%= Helper.esc(error) %></div>
      <div class="row"><button class="btn" type="submit">Save changes</button>
        <a href="#" onclick="document.getElementById('pwModal').classList.add('show');return false;">Change password</a></div>
    </form>

    <!-- Modal tukar password -->
    <div class="ov" id="pwModal">
      <form class="card mdl" id="pwForm" action="ProfileServlet" method="post" novalidate>
        <input type="hidden" name="action" value="password">
        <h3>Change Password</h3>
        <label>Current password</label><input name="currentPassword" id="pw0" type="password">
        <label>New password <small>(min. 8 characters)</small></label><input name="newPassword" id="pw1" type="password">
        <label>Confirm new password</label><input name="confirmPassword" id="pw2" type="password">
        <div class="err" id="pwErr"></div>
        <div class="row"><button class="btn" type="submit">Update password</button>
          <button type="button" class="btn ghost" onclick="document.getElementById('pwModal').classList.remove('show')">Cancel</button></div>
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
function val(id) { return document.getElementById(id).value.trim(); }
// Validation profil
document.getElementById('pf').addEventListener('submit', function (e) {
  var msg = !val('fullName') ? 'Please enter your full name.'
          : !/^\d{6}-\d{2}-\d{4}$/.test(val('ic')) ? 'IC number must follow xxxxxx-xx-xxxx.'
          : !val('gender') ? 'Please select your gender.'
          : !val('dob') ? 'Please enter your date of birth.'
          : !val('religion') ? 'Please select your religion.'
          : !/^01\d-?\d{7,8}$/.test(val('phone')) ? 'Phone number must look like 012-3456789.'
          : !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(val('email')) ? 'Please enter a valid email address.' : '';
  var f = document.getElementById('picInput').files[0];
  if (!msg && f && f.size > 5 * 1024 * 1024) msg = 'Picture must be smaller than 5 MB.';
  if (msg) { e.preventDefault(); document.getElementById('err').textContent = msg; }
});
// Preview gambar sebelum upload
document.getElementById('picInput').addEventListener('change', function () {
  var f = this.files[0]; if (!f) return;
  var r = new FileReader();
  r.onload = function () {
    var img = document.getElementById('picImg');
    img.src = r.result; img.hidden = false;
    var span = document.querySelector('#picBox span'); if (span) span.remove();
  };
  r.readAsDataURL(f);
});
// Validation tukar password
document.getElementById('pwForm').addEventListener('submit', function (e) {
  var msg = !val('pw0') ? 'Enter your current password.'
          : val('pw1').length < 8 ? 'New password must be at least 8 characters.'
          : val('pw1') !== val('pw2') ? 'New passwords do not match.' : '';
  if (msg) { e.preventDefault(); document.getElementById('pwErr').textContent = msg; }
});
</script>
</body>
</html>
