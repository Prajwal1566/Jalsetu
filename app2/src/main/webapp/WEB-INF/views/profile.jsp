<%@ page contentType="text/html;charset=UTF-8" language="java" import="java.util.*,com.jalsetu.model.User,com.jalsetu.util.Html" %>
<%
    User u = (User) request.getAttribute("profileUser");
    List<String[]> areas = (List<String[]>) request.getAttribute("areas");
    String pErr = (String) request.getAttribute("profileErr"), pMsg = (String) request.getAttribute("profileMsg");
    String wErr = (String) request.getAttribute("pwErr"), wMsg = (String) request.getAttribute("pwMsg");
%>
<jsp:include page="/includes/header.jsp">
    <jsp:param name="title" value="My Profile"/><jsp:param name="active" value="profile"/><jsp:param name="css" value="dashboard"/>
</jsp:include>

<main class="dash">
    <section class="welcome"><div><h1>My Profile</h1><p>Update your details and keep your account secure.</p></div></section>
    <section class="panels">
        <form class="panel form" method="post" action="${ctx}/profile">
            <input type="hidden" name="csrf" value="<%= com.jalsetu.util.Html.esc(session.getAttribute("csrf")) %>">
            <h2>Personal details</h2>
            <input type="hidden" name="action" value="update">
            <% if (pErr != null) { %><div class="msg"><%= Html.esc(pErr) %></div><% } %>
            <% if (pMsg != null) { %><div class="msg ok"><%= Html.esc(pMsg) %></div><% } %>
            <% if (u != null) { %>
            <label>Full name<input type="text" name="name" value="<%= Html.esc(u.getFullName()) %>" required maxlength="100"></label>
            <label>Email<input type="email" value="<%= Html.esc(u.getEmail()) %>" disabled></label>
            <label>Phone<input type="tel" name="phone" value="<%= Html.esc(u.getPhone()) %>" pattern="[0-9]{10}" title="10 digit mobile number" required></label>
            <label>Ward
                <select name="areaId">
                    <option value="">Select ward</option>
                    <% if (areas != null) for (String[] a : areas) { %>
                    <option value="<%= Html.esc(a[0]) %>" <%= u.getAreaId() != null && String.valueOf(u.getAreaId()).equals(a[0]) ? "selected" : "" %>><%= Html.esc(a[1]) %></option>
                    <% } %>
                </select>
            </label>
            <button class="btn btn-primary" type="submit">Save changes</button>
            <% } %>
        </form>

        <form class="panel form" method="post" action="${ctx}/profile">
            <input type="hidden" name="csrf" value="<%= com.jalsetu.util.Html.esc(session.getAttribute("csrf")) %>">
            <h2>Change password</h2>
            <input type="hidden" name="action" value="password">
            <% if (wErr != null) { %><div class="msg"><%= Html.esc(wErr) %></div><% } %>
            <% if (wMsg != null) { %><div class="msg ok"><%= Html.esc(wMsg) %></div><% } %>
            <label>Old password<input type="password" name="oldPassword" required autocomplete="current-password"></label>
            <label>New password<input type="password" name="newPassword" required minlength="8" autocomplete="new-password"></label>
            <label>Confirm new password<input type="password" name="confirmPassword" required minlength="8" autocomplete="new-password"></label>
            <button class="btn btn-primary" type="submit">Change password</button>
        </form>
    </section>
</main>
<jsp:include page="/includes/footer.jsp"/>
