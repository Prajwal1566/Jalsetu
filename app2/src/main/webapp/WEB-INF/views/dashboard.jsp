<%@ page contentType="text/html;charset=UTF-8" language="java" import="java.util.*,com.jalsetu.model.Complaint,com.jalsetu.util.Html" %>
<%
    int[] counts = (int[]) request.getAttribute("counts");
    if (counts == null) counts = new int[3];
    List<Complaint> recent = (List<Complaint>) request.getAttribute("recent");
    List<String[]> schedules = (List<String[]>) request.getAttribute("schedules");
    String areaName = (String) request.getAttribute("areaName");
%>
<jsp:include page="/includes/header.jsp">
    <jsp:param name="title" value="Home"/><jsp:param name="active" value="dashboard"/><jsp:param name="css" value="dashboard"/>
</jsp:include>

<main class="dash">
    <section class="welcome">
        <div>
            <h1>Hello, <%= Html.esc(session.getAttribute("userName")) %></h1>
            <p><%= areaName == null ? "Add your ward in My Profile to see your water schedule." : "Your ward: " + Html.esc(areaName) %></p>
        </div>
        <a class="btn btn-primary btn-lg" href="${ctx}/services"><svg class="ic"><use href="#i-horn"/></svg>Report a Complaint</a>
    </section>

    <% if (request.getAttribute("error") != null) { %><div class="msg">${error}</div><% } %>

    <section class="stats">
        <div class="stat"><span class="badge b-orange"><svg><use href="#i-info"/></svg></span><div><strong><%= counts[0] %></strong><span>Pending</span></div></div>
        <div class="stat"><span class="badge b-blue"><svg><use href="#i-gear"/></svg></span><div><strong><%= counts[1] %></strong><span>In progress</span></div></div>
        <div class="stat"><span class="badge b-green"><svg><use href="#i-shield"/></svg></span><div><strong><%= counts[2] %></strong><span>Resolved</span></div></div>
    </section>

    <section class="panels">
        <div class="panel">
            <div class="panel-head"><h2>Recent complaints</h2><a href="${ctx}/complaints">View all</a></div>
            <% if (recent == null || recent.isEmpty()) { %>
                <p class="empty">No complaints yet. Report a water problem and it will show up here.</p>
            <% } else { %>
                <div class="table-wrap"><table>
                    <tr><th>ID</th><th>Category</th><th>Status</th><th>Date</th></tr>
                    <% for (Complaint c : recent) { %>
                    <tr>
                        <td>#<%= c.getId() %></td>
                        <td><%= Html.esc(c.getCategory().replace('_', ' ')) %></td>
                        <td><span class="st st-<%= Html.esc(c.getStatus().toLowerCase()) %>"><%= Html.esc(c.getStatus().replace('_', ' ')) %></span></td>
                        <td><%= Html.esc(c.getCreatedAt()) %></td>
                    </tr>
                    <% } %>
                </table></div>
            <% } %>
        </div>

        <div class="panel">
            <div class="panel-head"><h2>Water supply schedule</h2><a href="${ctx}/schedule?ward=${areaId}">Details</a></div>
            <% if (schedules == null || schedules.isEmpty()) { %>
                <p class="empty">No schedule has been published for your ward yet.</p>
            <% } else { for (String[] s : schedules) { %>
                <div class="slot"><strong><%= Html.esc(s[0]) %></strong><span><%= Html.esc(s[1]) %></span><em><%= Html.esc(s[2]) %></em></div>
            <% } } %>
            <div class="quick">
                <a class="btn btn-outline" href="${ctx}/complaints">Track complaint</a>
                <a class="btn btn-outline" href="${ctx}/profile">My profile</a>
            </div>
        </div>
    </section>
</main>
<jsp:include page="/includes/footer.jsp"/>
