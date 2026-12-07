<%@ page contentType="text/html;charset=UTF-8" language="java" import="java.util.*,com.jalsetu.util.Html,com.jalsetu.util.Categories" %>
<%
    List<String[]> areas = (List<String[]>) request.getAttribute("areas");
    List<String[]> schedules = (List<String[]>) request.getAttribute("schedules");
    Integer ward = (Integer) request.getAttribute("ward");
    Integer userArea = (Integer) request.getAttribute("userArea");
    String fCat = (String) request.getAttribute("fCategory"), fDesc = (String) request.getAttribute("fDesc"), fArea = (String) request.getAttribute("fArea");
    if (fArea == null || fArea.isEmpty()) fArea = userArea == null ? "" : String.valueOf(userArea);
%>
<jsp:include page="/includes/header.jsp">
    <jsp:param name="title" value="Water Services"/><jsp:param name="active" value="services"/><jsp:param name="css" value="dashboard"/>
</jsp:include>
<link rel="stylesheet" href="${ctx}/assets/css/pages.css">

<main class="dash">
    <section class="welcome"><div><h1>Water Services</h1><p>Check your supply timings and report a problem.</p></div></section>
    <% if (request.getAttribute("pageErr") != null) { %><div class="msg">${pageErr}</div><% } %>

    <section class="panels">
        <div class="panel">
            <div class="panel-head"><h2>Supply schedule</h2></div>
            <form class="inline" method="get" action="${ctx}/services">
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
                <p class="empty"><%= ward == null ? "Choose a ward to see its schedule." : "No schedule has been published for this ward yet." %></p>
            <% } else { for (String[] s : schedules) { %>
                <div class="slot"><strong><%= Html.esc(s[0]) %></strong><span><%= Html.esc(s[1]) %></span><em><%= Html.esc(s[2]) %></em></div>
            <% } } %>
        </div>

        <form class="panel form" method="post" action="${ctx}/services">
            <input type="hidden" name="csrf" value="<%= com.jalsetu.util.Html.esc(session.getAttribute("csrf")) %>">
            <h2>Report a problem</h2>
            <% if (request.getAttribute("formErr") != null) { %><div class="msg"><%= Html.esc(request.getAttribute("formErr")) %></div><% } %>
            <label>Type of problem
                <select name="category" required>
                    <option value="">Select type</option>
                    <% for (String[] c : Categories.ALL) { %>
                    <option value="<%= c[0] %>" <%= c[0].equals(fCat) ? "selected" : "" %>><%= c[1] %></option>
                    <% } %>
                </select>
            </label>
            <label>Your ward
                <select name="areaId" required>
                    <option value="">Select ward</option>
                    <% if (areas != null) for (String[] a : areas) { %>
                    <option value="<%= Html.esc(a[0]) %>" <%= a[0].equals(fArea) ? "selected" : "" %>><%= Html.esc(a[1]) %></option>
                    <% } %>
                </select>
            </label>
            <label>Describe the problem
                <textarea name="description" rows="5" minlength="10" maxlength="1000" required placeholder="Where is the problem and since when?"><%= Html.esc(fDesc) %></textarea>
            </label>
            <button class="btn btn-primary" type="submit">Submit complaint</button>
        </form>
    </section>
</main>
<jsp:include page="/includes/footer.jsp"/>
