<%@ page contentType="text/html;charset=UTF-8" language="java" import="com.jalsetu.model.Complaint,com.jalsetu.util.Html,com.jalsetu.util.Categories" %>
<%
    Complaint c = (Complaint) request.getAttribute("complaint");
    String s = c.getStatus();
    int stage = "IN_PROGRESS".equals(s) ? 1 : "RESOLVED".equals(s) ? 2 : 0;
    boolean rejected = "REJECTED".equals(s);
    String[] steps = {"Submitted", "In progress", "Resolved"};
%>
<jsp:include page="/includes/header.jsp">
    <jsp:param name="title" value="Complaint"/><jsp:param name="active" value="complaints"/><jsp:param name="css" value="dashboard"/>
</jsp:include>
<link rel="stylesheet" href="${ctx}/assets/css/pages.css">

<main class="dash">
    <a class="link" href="${ctx}/complaints">&larr; Back to my complaints</a>
    <% if (request.getParameter("new") != null) { %><div class="msg ok">Complaint submitted. Your complaint ID is #<%= c.getId() %>.</div><% } %>

    <div class="panel">
        <div class="panel-head">
            <h2>Complaint #<%= c.getId() %> &middot; <%= Html.esc(Categories.label(c.getCategory())) %></h2>
            <span class="st st-<%= Html.esc(s.toLowerCase()) %>"><%= Html.esc(s.replace('_', ' ')) %></span>
        </div>

        <ol class="stepper">
            <% for (int i = 0; i < steps.length; i++) {
                   if (rejected && i > 0) break; %>
            <li class="<%= i < stage ? "done" : i == stage ? (stage == 2 ? "done" : "now") : "" %>"><span><%= i + 1 %></span><%= steps[i] %></li>
            <% } %>
            <% if (rejected) { %><li class="bad"><span>!</span>Rejected</li><% } %>
        </ol>

        <dl class="facts">
            <div><dt>Ward</dt><dd><%= Html.esc(c.getAreaName()) %></dd></div>
            <div><dt>Submitted</dt><dd><%= Html.esc(c.getCreatedAt()) %></dd></div>
            <div><dt>Last updated</dt><dd><%= Html.esc(c.getUpdatedAt()) %></dd></div>
        </dl>

        <h3 class="sub">Your description</h3>
        <p class="text"><%= Html.esc(c.getDescription()) %></p>

        <h3 class="sub">Response from the water office</h3>
        <% if (c.getAdminRemarks() == null || c.getAdminRemarks().isBlank()) { %>
            <p class="empty">No response yet. We will update this page as soon as there is progress.</p>
        <% } else { %>
            <p class="text remark"><%= Html.esc(c.getAdminRemarks()) %></p>
        <% } %>
    </div>
</main>
<jsp:include page="/includes/footer.jsp"/>
