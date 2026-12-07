<%@ page contentType="text/html;charset=UTF-8" language="java" import="com.jalsetu.util.Html,com.jalsetu.util.Categories" %>
<%
    String[] c = (String[]) request.getAttribute("c");   // id, resident, phone, ward, category, description, status, remarks, created, updated
    String[][] statuses = {{"PENDING", "Pending"}, {"IN_PROGRESS", "In progress"}, {"RESOLVED", "Resolved"}, {"REJECTED", "Rejected"}};
%>
<jsp:include page="/includes/header.jsp">
    <jsp:param name="title" value="Admin"/><jsp:param name="active" value="manage"/><jsp:param name="css" value="dashboard"/>
</jsp:include>
<link rel="stylesheet" href="${ctx}/assets/css/pages.css">
<link rel="stylesheet" href="${ctx}/assets/css/admin.css">
<main class="dash">
<jsp:include page="/includes/admin-tabs.jsp"><jsp:param name="tab" value="complaints"/></jsp:include>
    <a class="link" href="${ctx}/admin/complaints">&larr; Back to complaints</a>
    <section class="panels">
        <div class="panel">
            <div class="panel-head">
                <h2>Complaint #<%= c[0] %> &middot; <%= Html.esc(Categories.label(c[4])) %></h2>
                <span class="st st-<%= Html.esc(c[6].toLowerCase()) %>"><%= Html.esc(c[6].replace('_', ' ')) %></span>
            </div>
            <dl class="facts">
                <div><dt>Resident</dt><dd><%= Html.esc(c[1]) %></dd></div>
                <div><dt>Phone</dt><dd><%= Html.esc(c[2]) %></dd></div>
                <div><dt>Ward</dt><dd><%= Html.esc(c[3]) %></dd></div>
                <div><dt>Submitted</dt><dd><%= Html.esc(c[8]) %></dd></div>
                <div><dt>Last updated</dt><dd><%= Html.esc(c[9]) %></dd></div>
            </dl>
            <h3 class="sub">Description</h3>
            <p class="text"><%= Html.esc(c[5]) %></p>
        </div>

        <form class="panel form" method="post" action="${ctx}/admin/complaints">
            <h2>Update status</h2>
            <input type="hidden" name="csrf" value="<%= Html.esc(session.getAttribute("csrf")) %>">
            <input type="hidden" name="id" value="<%= c[0] %>">
            <label>Status
                <select name="status">
                    <% for (String[] s : statuses) { %><option value="<%= s[0] %>" <%= s[0].equals(c[6]) ? "selected" : "" %>><%= s[1] %></option><% } %>
                </select>
            </label>
            <label>Response to the resident (shown on their page)
                <textarea name="remarks" rows="5" maxlength="300"><%= Html.esc(c[7]) %></textarea>
            </label>
            <button class="btn btn-primary" type="submit">Save update</button>
        </form>
    </section>
</main>
<jsp:include page="/includes/footer.jsp"/>
