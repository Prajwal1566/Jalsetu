<%@ page contentType="text/html;charset=UTF-8" language="java" import="java.util.*,com.jalsetu.util.Html,com.jalsetu.util.Categories" %>
<%
    int[] o = (int[]) request.getAttribute("overview");
    if (o == null) o = new int[6];
    List<String[]> byCat = (List<String[]>) request.getAttribute("byCategory");
    List<String[]> byWard = (List<String[]>) request.getAttribute("byWard");
    List<String[]> recent = (List<String[]>) request.getAttribute("recent");
    int maxCat = 1, maxWard = 1;
    if (byCat != null) for (String[] r : byCat) maxCat = Math.max(maxCat, Integer.parseInt(r[1]));
    if (byWard != null) for (String[] r : byWard) maxWard = Math.max(maxWard, Integer.parseInt(r[1]));
%>
<jsp:include page="/includes/header.jsp">
    <jsp:param name="title" value="Home"/><jsp:param name="active" value="admin"/><jsp:param name="css" value="dashboard"/>
</jsp:include>
<link rel="stylesheet" href="${ctx}/assets/css/pages.css">
<link rel="stylesheet" href="${ctx}/assets/css/admin.css?v=78ee4f4ebc89">
<main class="dash">
<jsp:include page="/includes/admin-tabs.jsp"><jsp:param name="tab" value="dashboard"/></jsp:include>
    <section class="welcome">
        <div><h1>Admin Dashboard</h1><p>Overview of complaints and residents.</p></div>
        <a class="btn btn-primary btn-lg" href="${ctx}/admin/complaints?status=PENDING">Review pending (<%= o[2] %>)</a>
    </section>

    <section class="stats five">
        <div class="stat"><span class="badge b-blue"><svg><use href="#i-user"/></svg></span><div><strong><%= o[0] %></strong><span>Residents</span></div></div>
        <div class="stat"><span class="badge b-purple"><svg><use href="#i-horn"/></svg></span><div><strong><%= o[1] %></strong><span>Total complaints</span></div></div>
        <div class="stat"><span class="badge b-orange"><svg><use href="#i-info"/></svg></span><div><strong><%= o[2] %></strong><span>Pending</span></div></div>
        <div class="stat"><span class="badge b-blue"><svg><use href="#i-gear"/></svg></span><div><strong><%= o[3] %></strong><span>In progress</span></div></div>
        <div class="stat"><span class="badge b-green"><svg><use href="#i-shield"/></svg></span><div><strong><%= o[4] %></strong><span>Resolved</span></div></div>
    </section>

    <section class="panels">
        <div class="panel">
            <div class="panel-head"><h2>Latest complaints</h2><a href="${ctx}/admin/complaints">View all</a></div>
            <% if (recent == null || recent.isEmpty()) { %><p class="empty">No complaints yet.</p><% } else { %>
            <div class="table-wrap"><table>
                <tr><th>ID</th><th>Resident</th><th>Ward</th><th>Problem</th><th>Status</th><th></th></tr>
                <% for (String[] r : recent) { %>
                <tr>
                    <td>#<%= r[0] %></td><td><%= Html.esc(r[1]) %></td><td><%= Html.esc(r[2]) %></td>
                    <td><%= Html.esc(Categories.label(r[3])) %></td>
                    <td><span class="st st-<%= Html.esc(r[4].toLowerCase()) %>"><%= Html.esc(r[4].replace('_', ' ')) %></span></td>
                    <td><a class="link" href="${ctx}/admin/complaints?id=<%= r[0] %>">Manage</a></td>
                </tr>
                <% } %>
            </table></div>
            <% } %>
        </div>

        <div class="panel">
            <h2>Quick actions</h2>
            <div class="actions">
                <a class="btn btn-outline" href="${ctx}/admin/complaints?status=PENDING">Pending complaints</a>
                <a class="btn btn-outline" href="${ctx}/admin/schedules">Add schedule</a>
                <a class="btn btn-outline" href="${ctx}/admin/areas">Add ward</a>
                <a class="btn btn-outline" href="${ctx}/admin/users">Manage users</a>
            </div>
        </div>
    </section>

    <section class="panels">
        <div class="panel">
            <h2>Complaints by problem</h2>
            <% if (byCat == null || byCat.isEmpty()) { %><p class="empty">No data yet.</p><% } else { %>
            <div id="cat-donut-chart">
                <% for (String[] r : byCat) { %>
                <div class="bar" data-label="<%= Html.esc(Categories.label(r[0])) %>" data-val="<%= r[1] %>"><span><%= Html.esc(Categories.label(r[0])) %></span><div class="track"><i style="width:<%= Integer.parseInt(r[1]) * 100 / maxCat %>%"></i></div><b><%= r[1] %></b></div>
                <% } %>
            </div>
            <% } %>
        </div>
        <div class="panel">
            <h2>Complaints by ward</h2>
            <% if (byWard == null || byWard.isEmpty()) { %><p class="empty">No wards yet.</p><% } else for (String[] r : byWard) { %>
            <div class="bar"><span><%= Html.esc(r[0]) %></span><div class="track"><i style="width:<%= Integer.parseInt(r[1]) * 100 / maxWard %>%"></i></div><b><%= r[1] %></b></div>
            <% } %>
        </div>
    </section>
</main>
<jsp:include page="/includes/footer.jsp"/>
