<%@ page contentType="text/html;charset=UTF-8" language="java" import="java.util.*,com.jalsetu.model.Complaint,com.jalsetu.util.Html,com.jalsetu.util.Categories" %>
<%
    List<Complaint> list = (List<Complaint>) request.getAttribute("complaints");
    String status = (String) request.getAttribute("status");
    String[][] filters = {{"", "All"}, {"PENDING", "Pending"}, {"IN_PROGRESS", "In progress"}, {"RESOLVED", "Resolved"}, {"REJECTED", "Rejected"}};
%>
<jsp:include page="/includes/header.jsp">
    <jsp:param name="title" value="My Complaints"/><jsp:param name="active" value="complaints"/><jsp:param name="css" value="dashboard"/>
</jsp:include>
<link rel="stylesheet" href="${ctx}/assets/css/pages.css">

<main class="dash">
    <section class="welcome">
        <div><h1>My Complaints</h1><p>Track the status of every problem you reported.</p></div>
        <a class="btn btn-primary btn-lg" href="${ctx}/services"><svg class="ic"><use href="#i-horn"/></svg>New complaint</a>
    </section>
    <% if (request.getAttribute("error") != null) { %><div class="msg">${error}</div><% } %>

    <div class="chips">
        <% for (String[] f : filters) { boolean on = f[0].equals(status == null ? "" : status); %>
        <a class="chip <%= on ? "on" : "" %>" href="${ctx}/complaints<%= f[0].isEmpty() ? "" : "?status=" + f[0] %>"><%= f[1] %></a>
        <% } %>
    </div>

    <div class="panel">
        <% if (list == null || list.isEmpty()) { %>
            <p class="empty">No complaints found. <a class="link" href="${ctx}/services">Report a problem</a></p>
        <% } else { %>
        <div class="table-wrap"><table>
            <tr><th>ID</th><th>Problem</th><th>Ward</th><th>Status</th><th>Date</th><th></th></tr>
            <% for (Complaint c : list) { %>
            <tr>
                <td>#<%= c.getId() %></td>
                <td><%= Html.esc(Categories.label(c.getCategory())) %></td>
                <td><%= Html.esc(c.getAreaName()) %></td>
                <td><span class="st st-<%= Html.esc(c.getStatus().toLowerCase()) %>"><%= Html.esc(c.getStatus().replace('_', ' ')) %></span></td>
                <td><%= Html.esc(c.getCreatedAt()) %></td>
                <td><a class="link" href="${ctx}/complaints?id=<%= c.getId() %>">View</a></td>
            </tr>
            <% } %>
        </table></div>
        <% } %>
    </div>
</main>
<jsp:include page="/includes/footer.jsp"/>
