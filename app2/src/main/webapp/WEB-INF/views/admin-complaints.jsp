<%@ page contentType="text/html;charset=UTF-8" language="java" import="java.util.*,com.jalsetu.util.Html,com.jalsetu.util.Categories" %>
<%
    List<String[]> list = (List<String[]>) request.getAttribute("list");
    List<String[]> areas = (List<String[]>) request.getAttribute("areas");
    String status = (String) request.getAttribute("status");
    Integer ward = (Integer) request.getAttribute("ward");
    String[][] filters = {{"", "All"}, {"PENDING", "Pending"}, {"IN_PROGRESS", "In progress"}, {"RESOLVED", "Resolved"}, {"REJECTED", "Rejected"}};
%>
<jsp:include page="/includes/header.jsp">
    <jsp:param name="title" value="Admin"/><jsp:param name="active" value="manage"/><jsp:param name="css" value="dashboard"/>
</jsp:include>
<link rel="stylesheet" href="${ctx}/assets/css/pages.css">
<link rel="stylesheet" href="${ctx}/assets/css/admin.css">
<main class="dash">
<jsp:include page="/includes/admin-tabs.jsp"><jsp:param name="tab" value="complaints"/></jsp:include>
    <div class="filters">
        <div class="chips">
            <% for (String[] f : filters) { boolean on = f[0].equals(status == null ? "" : status); %>
            <a class="chip <%= on ? "on" : "" %>" href="${ctx}/admin/complaints?<%= f[0].isEmpty() ? "" : "status=" + f[0] + "&" %><%= ward == null ? "" : "ward=" + ward %>"><%= f[1] %></a>
            <% } %>
        </div>
        <form class="inline" method="get" action="${ctx}/admin/complaints">
            <% if (status != null) { %><input type="hidden" name="status" value="<%= Html.esc(status) %>"><% } %>
            <label>Ward
                <select name="ward" onchange="this.form.submit()">
                    <option value="">All wards</option>
                    <% if (areas != null) for (String[] a : areas) { %>
                    <option value="<%= Html.esc(a[0]) %>" <%= ward != null && String.valueOf(ward).equals(a[0]) ? "selected" : "" %>><%= Html.esc(a[1]) %></option>
                    <% } %>
                </select>
            </label>
            <noscript><button class="btn btn-outline" type="submit">Filter</button></noscript>
        </form>
    </div>

    <div class="panel">
        <% if (list == null || list.isEmpty()) { %><p class="empty">No complaints match these filters.</p><% } else { %>
        <div class="table-wrap"><table>
            <tr><th>ID</th><th>Resident</th><th>Ward</th><th>Problem</th><th>Status</th><th>Date</th><th></th></tr>
            <% for (String[] r : list) { %>
            <tr>
                <td>#<%= r[0] %></td><td><%= Html.esc(r[1]) %></td><td><%= Html.esc(r[2]) %></td>
                <td><%= Html.esc(Categories.label(r[3])) %></td>
                <td><span class="st st-<%= Html.esc(r[4].toLowerCase()) %>"><%= Html.esc(r[4].replace('_', ' ')) %></span></td>
                <td><%= Html.esc(r[5]) %></td>
                <td><a class="link" href="${ctx}/admin/complaints?id=<%= r[0] %>">Manage</a></td>
            </tr>
            <% } %>
        </table></div>
        <% } %>
    </div>
</main>
<jsp:include page="/includes/footer.jsp"/>
