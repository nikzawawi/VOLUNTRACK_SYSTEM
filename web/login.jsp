<%-- 
    Document   : login
    Created on : Dec 12, 2026, 7:13:11 PM
    Author     : nikmo
--%>

<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="com.voluntrack.util.Helper"%>
<%
    // Kalau sudah login, terus ke page utama
    if ("admin".equals(session.getAttribute("role"))) { response.sendRedirect("AdminDashboardServlet"); return; }
    if ("volunteer".equals(session.getAttribute("role"))) { response.sendRedirect("ProgramServlet"); return; }

    String err = (String) request.getAttribute("errMessage");
    String role = request.getParameter("role") == null ? "volunteer" : request.getParameter("role");
%>
<!DOCTYPE html>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Volun Track – Login</title>
<link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet">
<link rel="stylesheet" href="css/login.css">
</head>
<body>
<div class="shell">
  <aside class="hero">
    <svg class="deco" viewBox="0 0 200 200" fill="#fff"><path d="M100 10 10 60h180zM25 70h22v90H25zm44 0h22v90H69zm40 0h22v90h-22zm44 0h22v90h-22zM10 168h180v22H10z"/></svg>
    <div class="brand"><i>💙</i>Volun<span>Track</span></div>
    <div class="hero-body">
      <div class="tag">Malaysian Volunteer Centre</div>
      <h1>Give your time.<br>Grow your impact.</h1>
      <p>Connect with meaningful causes, build new skills, and turn your years into lasting change.</p>
    </div>
  </aside>

  <main class="main">
    <div class="top"><span>Malaysian Volunteer Centre</span><a href="login.jsp">Need help?</a></div>
    <div class="center">
      <section class="view active" id="login">
        <div class="eyebrow">Your community starts here</div>
        <h2>Welcome back.</h2>
        <p class="sub">Sign in to find opportunities and keep track of the difference you make.</p>
        <div class="card">
          <div class="seg">
            <button type="button" class="<%= role.equals("admin") ? "" : "on" %>" data-role="volunteer">🎓 Volunteer</button>
            <button type="button" class="<%= role.equals("admin") ? "on" : "" %>" data-role="admin">🛡️ Administrator</button>
          </div>

          <!-- Form hantar ke LoginServlet (Controller) -->
          <form id="loginForm" action="LoginServlet" method="post" novalidate>
            <input type="hidden" name="role" id="role" value="<%= Helper.esc(role) %>">

            <label for="lemail">Email</label>
            <div class="field">
              <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="3" y="5" width="18" height="14" rx="2"/><path d="m3 7 9 6 9-6"/></svg>
              <input id="lemail" name="email" type="email" placeholder="name@gmail.com"
                     value="<%= Helper.esc(request.getParameter("email")) %>" autocomplete="email">
            </div>

            <label for="lpass">Password</label>
            <div class="field">
              <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="4" y="11" width="16" height="10" rx="2"/><path d="M8 11V7a4 4 0 0 1 8 0v4"/></svg>
              <input id="lpass" name="password" type="password" placeholder="Enter your password" autocomplete="current-password">
              <button class="eye" type="button" aria-label="Show password" data-eye="lpass">👁</button>
            </div>

            <button class="btn" type="submit">→ Login</button>

            <% if (err != null) { %>
              <div class="msg err" id="lmsg"><%= Helper.esc(err) %></div>
            <% } else if (request.getParameter("registered") != null) { %>
              <div class="msg ok" id="lmsg">Account created. Please log in.</div>
            <% } else if (request.getParameter("logout") != null) { %>
              <div class="msg ok" id="lmsg">You have been logged out.</div>
            <% } else { %>
              <div class="msg" id="lmsg"></div>
            <% } %>
          </form>
          <p class="alt">New to Volun Track? <a class="link" href="register.jsp">Create an account</a></p>
        </div>
      </section>
    </div>
    <div class="foot">© 2026 Malaysian Volunteer Centre · Privacy policy · Terms of use</div>
  </main>
</div>

<script>
// Tunjuk / sembunyi password
document.querySelectorAll('[data-eye]').forEach(function (b) {
  b.addEventListener('click', function () {
    var i = document.getElementById(b.dataset.eye);
    i.type = i.type === 'password' ? 'text' : 'password';
  });
});
// Pilih role -> simpan dalam hidden input "role"
document.querySelectorAll('[data-role]').forEach(function (b) {
  b.addEventListener('click', function () {
    document.querySelectorAll('[data-role]').forEach(function (x) { x.classList.remove('on'); });
    b.classList.add('on');
    document.getElementById('role').value = b.dataset.role;
  });
});
// Client-side validation sebelum hantar ke server
document.getElementById('loginForm').addEventListener('submit', function (e) {
  var m = document.getElementById('lmsg');
  var re = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
  if (!re.test(document.getElementById('lemail').value)) {
    e.preventDefault(); m.className = 'msg err'; m.textContent = 'Please enter a valid email.';
  } else if (!document.getElementById('lpass').value) {
    e.preventDefault(); m.className = 'msg err'; m.textContent = 'Please enter your password.';
  }
});
</script>
</body>
</html>
