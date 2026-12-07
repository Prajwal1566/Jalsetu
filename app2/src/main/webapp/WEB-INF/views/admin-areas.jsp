<%@ page contentType="text/html;charset=UTF-8" language="java" import="java.util.*,com.jalsetu.util.Html" %>
<% List<String[]> list = (List<String[]>) request.getAttribute("list"); %>
<jsp:include page="/includes/header.jsp">
    <jsp:param name="title" value="Admin"/><jsp:param name="active" value="manage"/><jsp:param name="css" value="dashboard"/>
</jsp:include>
<link rel="stylesheet" href="${ctx}/assets/css/pages.css">
<link rel="stylesheet" href="${ctx}/assets/css/admin.css">
<main class="dash">
<jsp:include page="/includes/admin-tabs.jsp"><jsp:param name="tab" value="areas"/></jsp:include>
    <form class="panel form" method="post" action="${ctx}/admin/areas">
        <h2>Add ward</h2>
        <input type="hidden" name="csrf" value="<%= Html.esc(session.getAttribute("csrf")) %>">
        <label>Ward name<input type="text" name="name" maxlength="100" required placeholder="e.g. Ward 6"></label>
        <button class="btn btn-primary" type="submit">Add ward</button>
    </form>

    <div class="panel">
        <h2>Wards</h2>
        <% if (list == null || list.isEmpty()) { %><p class="empty">No wards yet.</p><% } else { %>
        <div class="table-wrap"><table>
            <tr><th>Ward</th><th>Residents</th><th>Complaints</th><th></th></tr>
            <% for (String[] r : list) { %>
            <tr>
                <td><%= Html.esc(r[1]) %></td><td><%= r[2] %></td><td><%= r[3] %></td>
                <td>
                    <form class="row-form" method="post" action="${ctx}/admin/areas" onsubmit="return confirm('Delete this ward?')">
                        <input type="hidden" name="csrf" value="<%= Html.esc(session.getAttribute("csrf")) %>">
                        <input type="hidden" name="action" value="delete"><input type="hidden" name="id" value="<%= r[0] %>">
                        <button class="btn-sm btn-danger" type="submit">Delete</button>
                    </form>
                </td>
            </tr>
            <% } %>
        </table></div>
        <% } %>
    </div>
</main>
<jsp:include page="/includes/footer.jsp"/>
