<%@ page contentType="text/html;charset=UTF-8" language="java" import="com.jalsetu.util.Html" %>
<%
    String tab = request.getParameter("tab");
    String[][] tabs = {{"dashboard", "Overview"}, {"complaints", "Complaints"}, {"schedules", "Schedules"}, {"areas", "Wards"}, {"users", "Users"}};
    String flashOk = (String) session.getAttribute("flash");
    String flashErr = (String) session.getAttribute("flashErr");
    session.removeAttribute("flash");
    session.removeAttribute("flashErr");
%>
<nav class="tabs">
    <% for (String[] t : tabs) { %>
    <a class="tab <%= t[0].equals(tab) ? "on" : "" %>" href="${ctx}/admin/<%= t[0] %>"><%= t[1] %></a>
    <% } %>
</nav>
<% if (flashOk != null) { %><div class="msg ok"><%= Html.esc(flashOk) %></div><% } %>
<% if (flashErr != null) { %><div class="msg"><%= Html.esc(flashErr) %></div><% } %>
