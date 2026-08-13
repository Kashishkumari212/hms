<%--
  Landing page: send everyone to /dashboard.
  AuthFilter will bounce guests to /login, logged-in users see their dashboard.
--%>
<% response.sendRedirect(request.getContextPath() + "/dashboard"); %>
