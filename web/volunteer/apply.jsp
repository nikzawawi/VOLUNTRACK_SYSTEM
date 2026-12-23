<%-- 
    Document   : apply
    Created on : Dec 12, 2026, 7:29:18 PM
    Author     : nikmo
--%>

<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="com.voluntrack.bean.*"%>
<%@page import="com.voluntrack.util.Helper"%>
<%!
    // Bina <option> untuk dropdown, pilih yang sama dengan nilai semasa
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
    ProgramBean p = (ProgramBean) request.getAttribute("program");
    if (p == null) { response.sendRedirect(request.getContextPath() + "/ProgramServlet"); return; }
    VolunteerBean v = (VolunteerBean) request.getAttribute("profile");
    boolean alreadyApplied = Boolean.TRUE.equals(request.getAttribute("alreadyApplied"));
    String error = (String) request.getAttribute("error");
    VolunteerBean me = (VolunteerBean) session.getAttribute("volunteer");

    boolean available = p.isAvailable();
    String label = available ? "Open" : (p.isFull() && "OPEN".equals(p.getStatus()) ? "Fully Booked" : "Closed");
    int pct = p.getFillPercent();
%>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Apply to Volunteer – VolunTrack</title>
  <link rel="stylesheet" href="css/apply.css">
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
      <div>
        <a href="ProgramServlet" class="back-link">← Back to Available Programs</a>
        <h2>Apply to Volunteer</h2>
        <p class="page-sub">Your details are taken from your profile, so you only fill them once.</p>
      </div>
      <div class="who"><div class="av"><%= Helper.initials(me.getFullName()) %></div>
        <div><%= Helper.esc(Helper.firstName(me.getFullName())) %><small>Volunteer</small></div></div>
    </div>

    <div class="apply-grid">
      <div class="apply-main">

      <% if (alreadyApplied || !available) { %>
        <!-- ===== Tidak boleh mohon ===== -->
        <section class="card">
          <div class="banner warn no-mb">
            <%= alreadyApplied ? "You have already applied for this program. Check its status in My Applications."
                               : "This program is closed and no longer accepts applications." %>
          </div>
          <div class="row">
            <a class="btn" href="<%= alreadyApplied ? "MyApplicationServlet" : "ProgramServlet" %>">
              <%= alreadyApplied ? "Go to My Applications" : "Browse Available Programs" %></a>
          </div>
        </section>

      <% } else if (v.isProfileComplete() && error == null) { %>
        <!-- ===== Profil lengkap: papar data & terus hantar ===== -->
        <form class="card" action="ApplyServlet" method="post">
          <input type="hidden" name="programId" value="<%= p.getProgramId() %>">
          <input type="hidden" name="action" value="apply">
          <div class="banner ok">✔ Your details were retrieved from your profile.</div>
          <div class="sum-head">
            <div class="pic-box small">
              <% if (v.getProfilePhoto() != null) { %><img src="<%= Helper.esc(v.getProfilePhoto()) %>" alt=""><% } else { %><span>👤</span><% } %>
            </div>
            <div>
              <h3 class="no-mb"><%= Helper.esc(v.getFullName()) %></h3>
              <a href="ProfileServlet">Edit in My Profile →</a>
            </div>
          </div>
          <dl class="dl">
            <dt>IC Number</dt><dd><%= Helper.esc(v.getIcNumber()) %></dd>
            <dt>Gender</dt><dd><%= Helper.esc(v.getGender()) %></dd>
            <dt>Date of Birth</dt><dd><%= Helper.date(v.getDateOfBirth()) %></dd>
            <dt>Religion</dt><dd><%= Helper.esc(v.getReligion()) %></dd>
            <dt>Blood Type</dt><dd><%= v.getBloodType() == null ? "-" : Helper.esc(v.getBloodType()) %></dd>
            <dt>Medical / Allergies</dt><dd><%= v.getMedicalNotes() == null || v.getMedicalNotes().isEmpty() ? "None" : Helper.esc(v.getMedicalNotes()) %></dd>
            <dt>Phone</dt><dd><%= Helper.esc(v.getPhone()) %></dd>
            <dt>Email</dt><dd><%= Helper.esc(v.getEmail()) %></dd>
          </dl>
          <div class="row">
            <button class="btn" type="submit">Submit Application</button>
            <a class="btn ghost" href="ProgramServlet">Cancel</a>
          </div>
        </form>

      <% } else { %>
        <!-- ===== Profil belum lengkap: isi sekali, simpan ke profil ===== -->
        <form class="card" id="firstTime" action="ApplyServlet" method="post" novalidate>
          <input type="hidden" name="programId" value="<%= p.getProgramId() %>">
          <input type="hidden" name="action" value="saveAndApply">
          <div class="banner warn">ⓘ Please complete your details once. They will be saved to your profile and reused for every future application.</div>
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
          <div class="err" id="err"><%= Helper.esc(error) %></div>
          <div class="row">
            <button class="btn" type="submit">Save &amp; Submit Application</button>
            <a class="btn ghost" href="ProgramServlet">Cancel</a>
          </div>
        </form>
        <script>
        // Client-side validation untuk medan wajib
        document.getElementById('firstTime').addEventListener('submit', function (e) {
          function val(id) { return document.getElementById(id).value.trim(); }
          var msg = !val('fullName') ? 'Please enter your full name.'
                  : !/^\d{6}-\d{2}-\d{4}$/.test(val('ic')) ? 'IC number must follow xxxxxx-xx-xxxx.'
                  : !val('gender') ? 'Please select your gender.'
                  : !val('dob') ? 'Please enter your date of birth.'
                  : !val('religion') ? 'Please select your religion.'
                  : !/^01\d-?\d{7,8}$/.test(val('phone')) ? 'Phone number must look like 012-3456789.'
                  : !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(val('email')) ? 'Please enter a valid email address.' : '';
          if (msg) { e.preventDefault(); document.getElementById('err').textContent = msg; }
        });
        </script>
      <% } %>
      </div>

      <!-- ===== Kolum kanan: butiran program ===== -->
      <aside class="prog-side">
        <div class="card prog-detail">
          <div class="prog-banner c-<%= p.getCategoryName() %>">
            <% if (p.getImagePath() != null) { %>
              <img src="<%= Helper.esc(p.getImagePath()) %>" alt="<%= Helper.esc(p.getTitle()) %>" class="prog-photo">
            <% } else { %>
              <span class="prog-emoji"><%= Helper.icon(p.getCategoryName()) %></span>
            <% } %>
            <span class="chip"><%= Helper.esc(p.getCategoryName()) %></span>
          </div>
          <div class="prog-body">
            <div class="prog-head">
              <div>
                <span class="prog-ref">Program #<%= String.format("%03d", p.getProgramId()) %> · <%= Helper.esc(p.getCategoryName()) %></span>
                <h3><%= Helper.esc(p.getTitle()) %></h3>
              </div>
              <span class="pill <%= available ? "OPEN" : "CLOSED" %>"><%= label %></span>
            </div>
            <div class="prog-desc-box">
              <span class="prog-sec-lbl">Description</span>
              <p class="prog-desc"><%= p.getDescription() == null || p.getDescription().isEmpty() ? "No description provided." : Helper.esc(p.getDescription()) %></p>
            </div>
            <div class="prog-meta">
              <div><span>📅 Start Date</span><b><%= Helper.date(p.getStartDate()) %></b></div>
              <div><span>🏁 End Date</span><b><%= Helper.date(p.getEndDate()) %></b></div>
              <div><span>🕗 Start Time</span><b><%= Helper.time(p.getStartTime()) %></b></div>
              <div><span>🕛 End Time</span><b><%= Helper.time(p.getEndTime()) %></b></div>
              <div><span>📍 Location</span><b><%= Helper.esc(p.getLocation()) %></b></div>
              <div><span>⏱️ Volunteer Hours</span><b><%= p.getVolunteerHours() %> Hours</b></div>
              <div class="meta-full"><span>⏳ Registration Deadline</span><b><%= Helper.date(p.getRegDeadline()) %></b></div>
            </div>
            <div class="slot-box">
              <div class="slot-top">
                <span>👥 Participant Quota</span>
                <b><%= p.getSlotsLeft() %> slots left (<%= p.getApprovedCount() %> / <%= p.getQuota() %>)</b>
              </div>
              <div class="prog <%= p.isFull() ? "full" : (pct >= 80 ? "near" : "") %>"><i style="width:<%= pct %>%"></i></div>
            </div>
          </div>
        </div>
      </aside>
    </div>

    <% String flash = (String) session.getAttribute("flash");
       if (flash != null) { session.removeAttribute("flash"); %>
      <div id="toast" class="show"><%= Helper.esc(flash) %></div>
      <script>setTimeout(function () { document.getElementById('toast').className = ''; }, 2800);</script>
    <% } %>
  </main>
</div>
</body>
</html>