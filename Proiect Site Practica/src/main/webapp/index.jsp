<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="t" tagdir="/WEB-INF/tags" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<c:choose>
    <c:when test="${not empty sessionScope.user and sessionScope.user.role eq 'ADMIN'}">
        <c:set var="dashboardLink" value="${pageContext.request.contextPath}/AdminDashboard" />
    </c:when>
    <c:when test="${not empty sessionScope.user and sessionScope.user.role eq 'COMPANY'}">
        <c:set var="dashboardLink" value="${pageContext.request.contextPath}/CompanyDashboard" />
    </c:when>
    <c:otherwise>
        <c:set var="dashboardLink" value="${pageContext.request.contextPath}/StudentDashboard" />
    </c:otherwise>
</c:choose>

<t:pageTemplate pageTitle="PracticePal">
    <div class="page-shell">
        <section class="hero-panel">
            <div class="hero-grid">
                <div class="page-intro">
                    <p class="eyebrow">Platforma de practica</p>
                    <h1 class="page-title">Un site mai clar pentru studenti, companii si administratie.</h1>
                    <p class="page-subtitle">
                        PracticePal centralizeaza oportunitatile de practica, aplicarea rapida, conversatiile directe
                        si monitorizarea progresului intr-o interfata moderna si aerisita.
                    </p>

                    <div class="page-actions">
                        <c:choose>
                            <c:when test="${empty sessionScope.user}">
                                <a href="${pageContext.request.contextPath}/Register" class="btn btn-primary btn-lg">Creeaza cont</a>
                                <a href="${pageContext.request.contextPath}/Login" class="btn btn-outline-secondary btn-lg">Intra in cont</a>
                            </c:when>
                            <c:otherwise>
                                <a href="${dashboardLink}" class="btn btn-primary btn-lg">Deschide dashboard-ul</a>
                                <a href="${pageContext.request.contextPath}/Listings" class="btn btn-outline-secondary btn-lg">Vezi oportunitatile</a>
                            </c:otherwise>
                        </c:choose>
                    </div>
                </div>

                <div class="hero-stats">
                    <div class="stat-card">
                        <span class="stat-label">Experienta</span>
                        <span class="stat-value">3 roluri</span>
                        <span class="stat-meta">Student, companie si admin intr-un singur flux coerent.</span>
                    </div>
                    <div class="stat-card">
                        <span class="stat-label">Descoperire</span>
                        <span class="stat-value">Smart</span>
                        <span class="stat-meta">Filtrare rapida dupa skill, locatie, mod de lucru si disponibilitate.</span>
                    </div>
                    <div class="stat-card">
                        <span class="stat-label">Comunicare</span>
                        <span class="stat-value">Direct</span>
                        <span class="stat-meta">Chat in aplicatie pentru raspunsuri rapide si mai putina frictiune.</span>
                    </div>
                </div>
            </div>
        </section>

        <section class="action-grid">
            <div class="action-card">
                <div class="action-icon"><i class="bi bi-search"></i></div>
                <div>
                    <h3>Cauta fara zgomot</h3>
                    <p>Lista de oportunitati este construita pentru scanare rapida, filtre clare si decizii mai usoare.</p>
                </div>
            </div>
            <div class="action-card">
                <div class="action-icon"><i class="bi bi-rocket-takeoff"></i></div>
                <div>
                    <h3>Aplica simplu</h3>
                    <p>Studentii vad imediat deadline-urile, statusul aplicatiilor si datele relevante din fiecare anunt.</p>
                </div>
            </div>
            <div class="action-card">
                <div class="action-icon"><i class="bi bi-shield-check"></i></div>
                <div>
                    <h3>Admin cu control</h3>
                    <p>Companiile, joburile si politicile globale sunt moderate intr-un dashboard mai bine structurat.</p>
                </div>
            </div>
        </section>

        <section class="surface-card">
            <div class="surface-card-body">
                <div class="section-header">
                    <div>
                        <h2 class="section-title">Ce obtii in noul design</h2>
                        <p class="section-copy">Accent pe claritate, viteza de folosire si reducerea pasilor inutili.</p>
                    </div>
                </div>

                <div class="metric-grid mt-4">
                    <div class="stat-card">
                        <span class="stat-label">Navigare</span>
                        <span class="stat-value">Focus</span>
                        <span class="stat-meta">Sidebar nou, actiuni rapide si acces direct la zonele importante.</span>
                    </div>
                    <div class="stat-card">
                        <span class="stat-label">Vizual</span>
                        <span class="stat-value">Minimal</span>
                        <span class="stat-meta">Mai putine blocuri greoaie, mai multa ierarhie si contrast util.</span>
                    </div>
                    <div class="stat-card">
                        <span class="stat-label">Confort</span>
                        <span class="stat-value">Tema</span>
                        <span class="stat-meta">Comutare rapida intre mod luminos si intunecat din orice pagina.</span>
                    </div>
                </div>
            </div>
        </section>
    </div>
</t:pageTemplate>
