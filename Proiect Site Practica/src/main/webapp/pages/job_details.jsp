<%@ page contentType="text/html; charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<%@ taglib prefix="t" tagdir="/WEB-INF/tags" %>

<t:pageTemplate pageTitle="Detalii pozitie">
    <div class="page-shell">
        <div class="page-actions">
            <a href="${pageContext.request.contextPath}/Listings" class="btn btn-outline-secondary">
                <i class="bi bi-arrow-left"></i>
                <span>Inapoi la listings</span>
            </a>
            <c:if test="${sessionScope.user.role ne 'COMPANY'}">
                <a href="${pageContext.request.contextPath}/CompanyProfile?userId=${job.company.id}" class="btn btn-outline-dark">
                    <i class="bi bi-building"></i>
                    <span>Vezi compania</span>
                </a>
            </c:if>
        </div>

        <section class="hero-panel">
            <div class="hero-grid">
                <div class="page-intro">
                    <p class="eyebrow">Detalii complete</p>
                    <h1 class="page-title">${job.title}</h1>
                    <p class="page-subtitle">
                        <strong><c:out value="${job.company.fullName}"/></strong>
                        <c:if test="${not empty job.location}">, <c:out value="${job.location}"/></c:if>.
                        Deadline: <c:out value="${job.deadline}"/>.
                    </p>

                    <div class="d-flex flex-wrap gap-2">
                        <span class="badge-soft ${job.approvalStatus == 'APPROVED' ? 'badge-soft-success' : (job.approvalStatus == 'REJECTED' ? 'badge-soft-danger' : 'badge-soft-warning')}">
                            Aprobare: <c:out value="${job.approvalStatus}"/>
                        </span>
                        <span class="badge-soft ${job.status == 'OPEN' ? 'badge-soft-accent' : 'badge-soft-neutral'}">
                            Status: <c:out value="${job.status}"/>
                        </span>
                        <c:if test="${not empty job.availability}">
                            <span class="badge-soft badge-soft-info"><c:out value="${job.availability}"/></span>
                        </c:if>
                        <c:if test="${not empty job.workMode}">
                            <span class="badge-soft badge-soft-secondary"><c:out value="${job.workMode}"/></span>
                        </c:if>
                    </div>
                </div>

                <div class="hero-stats">
                    <div class="stat-card">
                        <span class="stat-label">Locuri totale</span>
                        <span class="stat-value"><c:out value="${job.maxStudents}"/></span>
                        <span class="stat-meta">Numarul total de studenti care pot fi acceptati.</span>
                    </div>
                    <div class="stat-card">
                        <span class="stat-label">Locuri ocupate</span>
                        <span class="stat-value"><c:out value="${acceptedCount}"/></span>
                        <span class="stat-meta">Pozitii deja confirmate de companie.</span>
                    </div>
                    <div class="stat-card">
                        <span class="stat-label">Locuri ramase</span>
                        <span class="stat-value"><c:out value="${remainingSeats}"/></span>
                        <span class="stat-meta">Estimare rapida pentru a vedea daca merita sa aplici acum.</span>
                    </div>
                </div>
            </div>
        </section>

        <div class="job-grid">
            <section class="surface-card">
                <div class="surface-card-body">
                    <div class="section-header">
                        <div>
                            <h2 class="section-title">Descriere si cerinte</h2>
                            <p class="section-copy">Informatiile esentiale sunt grupate intr-o singura zona usor de scanat.</p>
                        </div>
                    </div>

                    <c:if test="${not empty job.bannerPath}">
                        <div class="job-card-media mt-4">
                            <img src="${pageContext.request.contextPath}/JobBanner?jobId=${job.id}" alt="Banner ${job.title}" loading="lazy" decoding="async">
                        </div>
                    </c:if>

                    <p class="job-description mt-4" style="white-space: pre-line;">
                        <c:out value="${job.description}"/>
                    </p>

                    <div class="d-flex flex-wrap gap-2 mt-4">
                        <c:forEach var="skill" items="${fn:split(job.skills, ',')}">
                            <c:if test="${not empty fn:trim(skill)}">
                                <span class="badge-soft badge-soft-neutral"><c:out value="${fn:trim(skill)}"/></span>
                            </c:if>
                        </c:forEach>
                    </div>
                </div>
            </section>

            <section class="surface-card">
                <div class="surface-card-body">
                    <div class="section-header">
                        <div>
                            <h2 class="section-title">Rezumat rapid</h2>
                            <p class="section-copy">Datele cele mai importante pentru decizie sunt separate de descriere.</p>
                        </div>
                    </div>

                    <div class="job-highlights mt-4">
                        <div class="info-pill">
                            <span class="info-pill-label">Companie</span>
                            <span class="info-pill-value"><c:out value="${job.company.fullName}"/></span>
                        </div>
                        <div class="info-pill">
                            <span class="info-pill-label">Locatie</span>
                            <span class="info-pill-value"><c:out value="${job.location}"/></span>
                        </div>
                        <div class="info-pill">
                            <span class="info-pill-label">Deadline</span>
                            <span class="info-pill-value"><c:out value="${job.deadline}"/></span>
                        </div>
                        <div class="info-pill">
                            <span class="info-pill-label">An vizat</span>
                            <span class="info-pill-value"><c:out value="${job.targetStudyYear}"/></span>
                        </div>
                        <div class="info-pill">
                            <span class="info-pill-label">Durata</span>
                            <span class="info-pill-value"><c:out value="${job.internshipWeeks}"/> sapt.</span>
                        </div>
                        <div class="info-pill">
                            <span class="info-pill-label">Disponibilitate</span>
                            <span class="info-pill-value"><c:out value="${job.availability}"/></span>
                        </div>
                    </div>

                    <c:if test="${sessionScope.user.role eq 'STUDENT' && not empty myApplication}">
                        <div class="card-form mt-4">
                            <div class="form-section-title mb-3">Aplicatia ta</div>
                            <div class="d-flex flex-wrap gap-2">
                                <span class="badge-soft badge-soft-accent">Status: <c:out value="${myApplication.status}"/></span>
                                <c:if test="${not empty myApplication.interviewResult}">
                                    <span class="badge-soft badge-soft-neutral">Interviu: <c:out value="${myApplication.interviewResult}"/></span>
                                </c:if>
                                <c:if test="${not empty myApplication.finalGrade}">
                                    <span class="badge-soft badge-soft-success">Nota: <c:out value="${myApplication.finalGrade}"/></span>
                                </c:if>
                            </div>
                        </div>
                    </c:if>
                </div>
            </section>
        </div>
    </div>
</t:pageTemplate>
