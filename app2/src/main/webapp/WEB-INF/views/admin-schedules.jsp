<%@ page contentType="text/html;charset=UTF-8" language="java" import="java.util.*,com.jalsetu.util.Html" %>
<%
    List<String[]> list = (List<String[]>) request.getAttribute("list");
    List<String[]> areas = (List<String[]>) request.getAttribute("areas");
    String[] days = {"MON", "TUE", "WED", "THU", "FRI", "SAT", "SUN"};
%>
<jsp:include page="/includes/header.jsp">
    <jsp:param name="title" value="Admin"/><jsp:param name="active" value="manage"/><jsp:param name="css" value="dashboard"/>
</jsp:include>
<link rel="stylesheet" href="${ctx}/assets/css/pages.css">
<link rel="stylesheet" href="${ctx}/assets/css/admin.css">
<main class="dash">
<jsp:include page="/includes/admin-tabs.jsp"><jsp:param name="tab" value="schedules"/></jsp:include>
    <form class="panel form" method="post" action="${ctx}/admin/schedules">
        <h2>Add supply schedule</h2>
        <input type="hidden" name="csrf" value="<%= Html.esc(session.getAttribute("csrf")) %>">
        <div class="add-grid">
            <label>Ward
                <select name="areaId" required>
                    <option value="">Select</option>
                    <% if (areas != null) for (String[] a : areas) { %><option value="<%= Html.esc(a[0]) %>"><%= Html.esc(a[1]) %></option><% } %>
                </select>
            </label>
            <label>Day
                <select name="day" required>
                    <% for (String d : days) { %><option value="<%= d %>"><%= d %></option><% } %>
                </select>
            </label>
            <label>Start<input type="time" name="start" required></label>
            <label>End<input type="time" name="end" required></label>
            <label>Notes<input type="text" name="notes" maxlength="200" placeholder="Optional"></label>
        </div>
        <button class="btn btn-primary" type="submit">Add schedule</button>
    </form>

    <div class="panel">
        <h2>All schedules</h2>
        <% if (list == null || list.isEmpty()) { %><p class="empty">No schedules yet.</p><% } else { %>
        <div class="table-wrap"><table>
            <tr><th>Ward</th><th>Day</th><th>Time</th><th>Notes</th><th></th></tr>
            <% for (String[] r : list) { %>
            <tr>
                <td><%= Html.esc(r[1]) %></td><td><%= Html.esc(r[2]) %></td><td><%= Html.esc(r[3]) %></td><td><%= Html.esc(r[4]) %></td>
                <td>
                    <form class="row-form" method="post" action="${ctx}/admin/schedules" onsubmit="return confirm('Remove this schedule?')">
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
