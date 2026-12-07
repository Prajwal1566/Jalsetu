<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<jsp:include page="/includes/header.jsp">
    <jsp:param name="title" value="About"/><jsp:param name="active" value="about"/><jsp:param name="css" value="dashboard"/>
</jsp:include>

<main class="dash">
    <section class="welcome"><div><h1>About JalSetu</h1><p>A bridge between villagers and the water office.</p></div></section>

    <section class="panels">
        <div class="panel">
            <h2>What is JalSetu?</h2>
            <p style="margin-top:12px">JalSetu (Jal = water, Setu = bridge) is a village water complaint and supply information system. Residents can report problems such as leakage, no supply, dirty water or a broken tap, check when water is supplied in their ward, and follow what happens to every complaint.</p>
            <p style="margin-top:12px">The village water office gets all complaints in one place, can update their status with remarks, and publishes the supply schedule for each ward.</p>
        </div>
        <div class="panel">
            <h2>How it works</h2>
            <div class="slot"><strong>1</strong><span>Register or login</span><em>Use your email or your Google account.</em></div>
            <div class="slot"><strong>2</strong><span>Report an issue</span><em>Choose the problem type, your ward and describe it.</em></div>
            <div class="slot"><strong>3</strong><span>Track the status</span><em>Pending, In progress, Resolved or Rejected, with remarks.</em></div>
            <div class="quick">
                <a class="btn btn-primary" href="${ctx}/services">Report Issue</a>
                <a class="btn btn-outline" href="${ctx}/schedule">Water Schedule</a>
            </div>
        </div>
    </section>
</main>
<jsp:include page="/includes/footer.jsp"/>
