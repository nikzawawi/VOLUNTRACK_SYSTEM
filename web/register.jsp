<%-- 
    Document   : register
    Created on : Dec 12, 2026, 7:15:11 PM
    Author     : nikmo
--%>

<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="com.voluntrack.util.Helper"%>
<%
    String err = (String) request.getAttribute("errMessage");
%>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Volun Track – Sign Up</title>
<link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet">
<link rel="stylesheet" href="css/sign-up.css">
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
      <section class="view active" id="signup">
        <div class="eyebrow">Join the community</div>
        <h2>Create your account.</h2>
        <p class="sub">Sign up with your email to start volunteering today.</p>
        <div class="card">

          <!-- Form hantar ke RegisterServlet -->
          <form id="signForm" action="RegisterServlet" method="post" novalidate>
            <div class="row2">
              <div>
                <label for="sname">Full name</label>
                <div class="field"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="12" cy="8" r="4"/><path d="M4 21c1-4 4-6 8-6s7 2 8 6"/></svg>
                <input id="sname" name="fullName" type="text" placeholder="Aisha Rahman"
                       value="<%= Helper.esc(request.getParameter("fullName")) %>"></div>
              </div>
              <div>
                <label for="sid">IC Number</label>
                <div class="field"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="3" y="5" width="18" height="14" rx="2"/><path d="M7 10h4M7 14h8"/></svg>
                <input id="sid" name="icNumber" type="text" placeholder="xxxxxx-xx-xxxx" maxlength="14"
                       value="<%= Helper.esc(request.getParameter("icNumber")) %>"></div>
              </div>
            </div>

            <label for="semail">Email</label>
            <div class="field"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="3" y="5" width="18" height="14" rx="2"/><path d="m3 7 9 6 9-6"/></svg>
              <input id="semail" name="email" type="email" placeholder="name@gmail.com"
                     value="<%= Helper.esc(request.getParameter("email")) %>"></div>

            <div class="row2">
              <div>
                <label for="spass">Password</label>
                <div class="field"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="4" y="11" width="16" height="10" rx="2"/><path d="M8 11V7a4 4 0 0 1 8 0v4"/></svg>
                <input id="spass" name="password" type="password" placeholder="Min. 8 characters">
                <button class="eye" type="button" aria-label="Show password" data-eye="spass">👁</button></div>
              </div>
              <div>
                <label for="sconf">Confirm password</label>
                <div class="field"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="4" y="11" width="16" height="10" rx="2"/><path d="M8 11V7a4 4 0 0 1 8 0v4"/></svg>
                <input id="sconf" name="confirmPassword" type="password" placeholder="Repeat password"></div>
              </div>
            </div>

            <div class="opts"><label><input type="checkbox" id="terms" name="terms" value="yes"> I agree to the Terms of use and Privacy policy</label></div>
            <button class="btn" type="submit">＋ Create account</button>
            <div class="msg <%= err != null ? "err" : "" %>" id="smsg"><%= Helper.esc(err) %></div>
          </form>
          <p class="alt">Already have an account? <a class="link" href="login.jsp">Log in</a></p>
        </div>
      </section>
    </div>
    <div class="foot">© 2026 Malaysian Volunteer Centre · Privacy policy · Terms of use</div>
  </main>
</div>

<script>
document.querySelectorAll('[data-eye]').forEach(function (b) {
  b.addEventListener('click', function () {
    var i = document.getElementById(b.dataset.eye);
    i.type = i.type === 'password' ? 'text' : 'password';
  });
});
// Client-side validation (server pun semak lagi dalam RegisterServlet)
document.getElementById('signForm').addEventListener('submit', function (e) {
  var m = document.getElementById('smsg');
  function stop(t) { e.preventDefault(); m.className = 'msg err'; m.textContent = t; }
  var reEmail = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
  var reIC = /^\d{6}-\d{2}-\d{4}$/;
  if (!document.getElementById('sname').value.trim()) return stop('Please enter your full name.');
  if (!reIC.test(document.getElementById('sid').value.trim())) return stop('IC number must follow xxxxxx-xx-xxxx.');
  if (!reEmail.test(document.getElementById('semail').value)) return stop('Please enter a valid email.');
  if (document.getElementById('spass').value.length < 8) return stop('Password must be at least 8 characters.');
  if (document.getElementById('spass').value !== document.getElementById('sconf').value) return stop('Passwords do not match.');
  if (!document.getElementById('terms').checked) return stop('Please accept the terms to continue.');
});
</script>
</body>
</html>