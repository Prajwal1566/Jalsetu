<%@ page contentType="text/html;charset=UTF-8" language="java" import="java.util.*,com.jalsetu.util.Html" %>
<%
    List<String[]> list = (List<String[]>) request.getAttribute("list");
    Object me = session.getAttribute("userId");
%>
<jsp:include page="/includes/header.jsp">
    <jsp:param name="title" value="Admin"/><jsp:param name="active" value="manage"/><jsp:param name="css" value="dashboard"/>
</jsp:include>
<link rel="stylesheet" href="${ctx}/assets/css/pages.css">
<link rel="stylesheet" href="${ctx}/assets/css/admin.css">
<main class="dash">
<jsp:include page="/includes/admin-tabs.jsp"><jsp:param name="tab" value="users"/></jsp:include>
    <div class="panel">
        <h2>Users</h2>
        <% if (list == null || list.isEmpty()) { %><p class="empty">No users yet.</p><% } else { %>
        <div class="table-wrap"><table>
            <tr><th>Name</th><th>Email</th><th>Phone</th><th>Role</th><th>Ward</th><th>Active</th><th>Joined</th><th></th></tr>
            <% for (String[] r : list) { boolean active = "YES".equals(r[6]); boolean self = String.valueOf(me).equals(r[0]); %>
            <tr>
                <td><%= Html.esc(r[1]) %></td><td><%= Html.esc(r[2]) %></td><td><%= Html.esc(r[3]) %></td>
                <td><%= Html.esc(r[4]) %></td><td><%= Html.esc(r[5]) %></td><td><%= r[6] %></td><td><%= Html.esc(r[7]) %></td>
                <td>
                    <% if (!"ADMIN".equals(r[4]) && !self) { %>
                    <% if (r[8] != null) { %><strong>Password reset requested</strong><% } %>
                    <form class="row-form" method="post" action="${ctx}/admin/users">
                        <input type="hidden" name="csrf" value="<%= Html.esc(session.getAttribute("csrf")) %>">
                        <input type="hidden" name="id" value="<%= r[0] %>"><input type="hidden" name="active" value="<%= active ? "0" : "1" %>">
                        <button class="btn-sm <%= active ? "btn-danger" : "btn-ok" %>" type="submit"><%= active ? "Deactivate" : "Activate" %></button>
                    </form>
                    <form class="row-form" method="post" action="${ctx}/admin/users" onsubmit="return confirm('Reset this resident\'s password?')">
                        <input type="hidden" name="csrf" value="<%= Html.esc(session.getAttribute("csrf")) %>">
                        <input type="hidden" name="action" value="reset"><input type="hidden" name="id" value="<%= r[0] %>">
                        <button class="btn-sm btn-ok" type="submit">Reset password</button>
                    </form>
                    <% } %>
                </td>
            </tr>
            <% } %>
        </table></div>
        <% } %>
    </div>
</main>
<jsp:include page="/includes/footer.jsp"/>
