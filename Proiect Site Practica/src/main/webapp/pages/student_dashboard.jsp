<%@ page contentType="text/html; charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<%@ taglib prefix="t" tagdir="/WEB-INF/tags" %>

<c:set var="acceptedCount" value="0" />
<c:set var="pendingCount" value="0" />
<c:set var="gradedCount" value="0" />

<c:forEach var="app" items="${applications}">
    <c:if test="${app.status == 'ACCEPTED'}"><c:set var="acceptedCount" value="${acceptedCount + 1}" /></c:if>
    <c:if test="${app.status == 'PENDING'}"><c:set var="pendingCount" value="${pendingCount + 1}" /></c:if>
    <c:if test="${not empty app.finalGrade}"><c:set var="gradedCount" value="${gradedCount + 1}" /></c:if>
</c:forEach>

<t:pageTemplate pageTitle="Dashboard Student">
    <div class="page-shell">
        <section class="hero-panel">
            <div class="hero-grid">
                <div class="page-intro">
                    <p class="eyebrow">Dashboard student</p>
                    <h1 class="page-title">Salut, ${sessionScope.user.name}</h1>
                    <p class="page-subtitle">
                        Tot ce tine de practica este acum grupat intr-un singur loc:
                        aplicatii, rezultate, profil si conversatii cu recruiterii.
                    </p>

                    <div class="page-actions">
                        <a href="${pageContext.request.contextPath}/Listings" class="btn btn-primary">Exploreaza oportunitatile</a>
                        <a href="${pageContext.request.contextPath}/StudentProfile" class="btn btn-outline-secondary">Editeaza profilul</a>
                    </div>
                </div>

                <div class="hero-stats">
                    <div class="stat-card">
                        <span class="stat-label">Aplicatii totale</span>
                        <span class="stat-value">${fn:length(applications)}</span>
                        <span class="stat-meta">Vezi rapid cate oportunitati urmaresti in acest moment.</span>
                    </div>
                    <div class="stat-card">
                        <span class="stat-label">Acceptate</span>
                        <span class="stat-value">${acceptedCount}</span>
                        <span class="stat-meta">Pozitii la care ai trecut de selectia finala.</span>
                    </div>
                    <div class="stat-card">
                        <span class="stat-label">Note finale</span>
                        <span class="stat-value">${gradedCount}</span>
                        <span class="stat-meta">Rezultate deja publicate pentru practica.</span>
                    </div>
                </div>
            </div>
        </section>

        <section class="action-grid">
            <a href="${pageContext.request.contextPath}/StudentProfile" class="action-card">
                <div class="action-icon"><i class="bi bi-person-lines-fill"></i></div>
                <div>
                    <h3>Profil complet</h3>
                    <p>Actualizeaza CV-ul, skill-urile si datele de contact ca sa aplici mai repede.</p>
                </div>
            </a>

            <a href="${pageContext.request.contextPath}/Chat" class="action-card">
                <div class="action-icon"><i class="bi bi-chat-square-text"></i></div>
                <div>
                    <h3>Mesaje directe</h3>
                    <p>Pastreaza legatura cu recruiterii fara sa iesi din platforma.</p>
                </div>
            </a>

            <a href="${pageContext.request.contextPath}/Listings" class="action-card">
                <div class="action-icon"><i class="bi bi-compass"></i></div>
                <div>
                    <h3>Oportunitati active</h3>
                    <p>Revino in listings pentru a cauta roluri dupa skill, locatie si program.</p>
                </div>
            </a>
        </section>

        <section class="table-shell">
            <div class="table-toolbar">
                <div class="section-header">
                    <div>
                        <h2 class="section-title">Aplicatiile mele</h2>
                        <p class="section-copy">Istoricul complet ramane vizibil, cu status, interviu si nota finala.</p>
                    </div>
                    <span class="badge-soft badge-soft-neutral">In asteptare: ${pendingCount}</span>
                </div>
            </div>

            <c:choose>
                <c:when test="${empty applications}">
                    <div class="surface-card-body">
                        <div class="empty-state">
                            <i class="bi bi-journal-text"></i>
                            <p>Nu ai aplicat inca la niciun internship. Incepe din listings si foloseste filtrele noi pentru a gasi ceva relevant.</p>
                        </div>
                    </div>
                </c:when>

                <c:otherwise>
                    <div class="table-responsive">
                        <table class="table align-middle table-hover">
                            <thead>
                            <tr>
                                <th>Pozitie</th>
                                <th>Companie</th>
                                <th>Status</th>
                                <th>Rezultat interviu</th>
                                <th>Nota finala</th>
                                <th>Aplicat la</th>
                            </tr>
                            </thead>
                            <tbody>
                            <c:forEach var="app" items="${applications}">
                                <tr>
                                    <td>
                                        <a href="${pageContext.request.contextPath}/JobDetails?jobId=${app.job.id}">
                                            <c:out value="${app.job.title}"/>
                                        </a>
                                    </td>
                                    <td><c:out value="${app.job.company.fullName}"/></td>
                                    <td>
                                        <span class="badge-soft ${app.status == 'ACCEPTED' ? 'badge-soft-success' : (app.status == 'REJECTED' ? 'badge-soft-danger' : 'badge-soft-neutral')}">
                                            <c:out value="${app.status}"/>
                                        </span>
                                    </td>
                                    <td>
                                        <c:choose>
                                            <c:when test="${not empty app.interviewResult}"><c:out value="${app.interviewResult}"/></c:when>
                                            <c:otherwise><span class="text-muted">-</span></c:otherwise>
                                        </c:choose>
                                    </td>
                                    <td>
                                        <c:choose>
                                            <c:when test="${not empty app.finalGrade}"><strong><c:out value="${app.finalGrade}"/></strong></c:when>
                                            <c:otherwise><span class="text-muted">-</span></c:otherwise>
                                        </c:choose>
                                    </td>
                                    <td><c:out value="${fn:replace(fn:substring(app.appliedAt, 0, 19), 'T', ' ')}"/></td>
                                </tr>
                            </c:forEach>
                            </tbody>
                        </table>
                    </div>
                </c:otherwise>
            </c:choose>
        </section>
    </div>
</t:pageTemplate>
