<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<jsp:include page="/includes/header.jsp">
    <jsp:param name="title" value="Your Village Water Companion"/><jsp:param name="active" value="home"/>
</jsp:include>

<!-- HERO -->
<header class="hero">
    <div class="hero-text">
        <h1 class="hero-title">Jal<span>Setu</span></h1>
        <svg class="hero-swoosh" viewBox="0 0 260 14" aria-hidden="true"><path d="M2 10C75 3 175 1 258 6" fill="none" stroke="currentColor" stroke-width="3" stroke-linecap="round"/></svg>
        <h2>Your Village Water Companion</h2>
        <p>Report water problems, check complaint status<br>and get latest water supply information &mdash; all in one place.</p>
        <div class="hero-actions">
            <a class="btn btn-primary btn-lg" href="${pageContext.request.contextPath}/services"><svg class="ic"><use href="#i-horn"/></svg>Report a Complaint<svg class="ic"><use href="#i-arrow"/></svg></a>
            <a class="btn btn-outline btn-lg" href="${pageContext.request.contextPath}/complaints"><svg class="ic"><use href="#i-pin"/></svg>Check Status</a>
        </div>
    </div>
    <div class="hero-photo">
        <svg class="hero-drops" viewBox="0 0 48 48" aria-hidden="true">
            <path d="M18 14c-4-4-9-6-13-4 2 4 6 7 11 7M26 8c-2-4-2-7 1-8 3 2 3 6 1 9M31 19c4-2 9-1 12 2-4 2-8 2-12 0" fill="currentColor"/>
        </svg>
        <div class="hero-photo-frame">
            <img src="${pageContext.request.contextPath}/assets/images/hero.jpg" alt="Clean water flowing from a village tap into a hand">
        </div>
    </div>
</header>

<!-- FEATURE CARDS -->
<main>
    <section class="cards">
        <a class="card" href="${pageContext.request.contextPath}/services">
            <span class="badge b-blue"><svg><use href="#i-drop"/></svg></span>
            <span class="card-body"><h3>Report Issues</h3><p>Share pipeline leakage, water shortage and more.</p></span>
            <span class="go"><svg><use href="#i-arrow"/></svg></span>
        </a>
        <a class="card" href="${pageContext.request.contextPath}/complaints">
            <span class="badge b-green"><svg><use href="#i-search"/></svg></span>
            <span class="card-body"><h3>Track Status</h3><p>Know the status of your complaint.</p></span>
            <span class="go"><svg><use href="#i-arrow"/></svg></span>
        </a>
        <a class="card" href="${pageContext.request.contextPath}/schedule">
            <span class="badge b-orange"><svg><use href="#i-cal"/></svg></span>
            <span class="card-body"><h3>Water Schedule</h3><p>Pick your ward and see its supply timings.</p></span>
            <span class="go"><svg><use href="#i-arrow"/></svg></span>
        </a>
        <a class="card" href="${pageContext.request.contextPath}/login.jsp">
            <span class="badge b-purple"><svg><use href="#i-shield"/></svg></span>
            <span class="card-body"><h3>Admin Support</h3><p>Efficient management for better service.</p></span>
            <span class="go"><svg><use href="#i-arrow"/></svg></span>
        </a>
    </section>

    <section class="tagline">
        <svg class="village" viewBox="0 0 360 80" aria-hidden="true">
            <path d="M0 80V66c60-8 130-8 190-2 60 5 120 2 170-4v20z" fill="#bcd6f7"/>
            <g fill="#4d8fe8"><circle cx="34" cy="26" r="16"/><circle cx="22" cy="36" r="12"/><circle cx="46" cy="36" r="12"/><rect x="31" y="40" width="6" height="26"/>
            <path d="M70 66V52l16-11 16 11v14zM128 66V46l18-12 18 12v20zM176 66V54l13-9 13 9v12z"/><circle cx="108" cy="50" r="8"/><circle cx="222" cy="54" r="9"/></g>
        </svg>
        <div class="tagline-mid">
            <span class="tagline-rule"></span>
            <p>Together for a <em>Water Secure</em> Village</p>
            <span class="tagline-rule"></span>
        </div>
        <svg class="drop-end"><use href="#i-drop"/></svg>
    </section>
</main>
<jsp:include page="/includes/footer.jsp"/>
