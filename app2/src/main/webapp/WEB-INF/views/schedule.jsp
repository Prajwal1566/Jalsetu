<%@ page contentType="text/html;charset=UTF-8" language="java" import="java.util.*,com.jalsetu.util.Html" %>
<%
    List<String[]> areas = (List<String[]>) request.getAttribute("areas");
    List<String[]> schedules = (List<String[]>) request.getAttribute("schedules");
    Integer ward = (Integer) request.getAttribute("ward");
%>
<jsp:include page="/includes/header.jsp">
    <jsp:param name="title" value="Water Schedule"/><jsp:param name="active" value="schedule"/><jsp:param name="css" value="dashboard"/>
</jsp:include>
<link rel="stylesheet" href="${ctx}/assets/css/pages.css">

<main class="dash">
    <section class="welcome"><div><h1>Water Schedule</h1><p>Choose your ward to see when water is supplied.</p></div></section>
    <% if (request.getAttribute("pageErr") != null) { %><div class="msg">${pageErr}</div><% } %>

    <section class="panel">
        <form class="inline" method="get" action="${ctx}/schedule">
            <label>Ward
                <select name="ward" onchange="this.form.submit()">
                    <option value="">Select ward</option>
                    <% if (areas != null) for (String[] a : areas) { %>
                    <option value="<%= Html.esc(a[0]) %>" <%= ward != null && String.valueOf(ward).equals(a[0]) ? "selected" : "" %>><%= Html.esc(a[1]) %></option>
                    <% } %>
                </select>
            </label>
            <noscript><button class="btn btn-outline" type="submit">Show</button></noscript>
        </form>
        <% if (schedules == null || schedules.isEmpty()) { %>
            <p class="empty"><%= ward == null ? "Select a ward from the list to see its schedule." : "No schedule has been published for this ward yet." %></p>
        <% } else { for (String[] s : schedules) { %>
            <div class="slot"><strong><%= Html.esc(s[0]) %></strong><span><%= Html.esc(s[1]) %></span><em><%= Html.esc(s[2]) %></em></div>
        <% } } %>
    </section>
</main>
<jsp:include page="/includes/footer.jsp"/>
