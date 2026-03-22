<%@ page contentType="text/html; charset=UTF-8" %>
<%@ taglib prefix="t" tagdir="/WEB-INF/tags" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>

<c:set var="approvedCount" value="0" />
<c:set var="pendingCount" value="0" />
<c:set var="openCount" value="0" />

<c:forEach var="job" items="${jobPostings}">
    <c:if test="${job.approvalStatus == 'APPROVED'}"><c:set var="approvedCount" value="${approvedCount + 1}" /></c:if>
    <c:if test="${job.approvalStatus == 'PENDING'}"><c:set var="pendingCount" value="${pendingCount + 1}" /></c:if>
    <c:if test="${job.status == 'OPEN' or empty job.status}"><c:set var="openCount" value="${openCount + 1}" /></c:if>
</c:forEach>

<t:pageTemplate pageTitle="Company Dashboard">
    <div class="page-shell page-shell-wide">
        <section class="hero-panel">
            <div class="hero-grid">
                <div class="page-intro">
                    <p class="eyebrow">Dashboard companie</p>
                    <h1 class="page-title">Gestioneaza anunturile si candidatii dintr-un flux mai clar.</h1>
                    <p class="page-subtitle">
                        Publicarea, moderarea, editarea si evaluarea aplicantilor sunt grupate pe aceeasi pagina,
                        cu accent pe viteza si vizibilitate mai buna asupra statusurilor.
                    </p>

                    <div class="page-actions">
                        <a href="${pageContext.request.contextPath}/CompanyProfile" class="btn btn-primary">Profil companie</a>
                        <a href="${pageContext.request.contextPath}/Listings" class="btn btn-outline-secondary">Vezi listings</a>
                    </div>
                </div>

                <div class="hero-stats">
                    <div class="stat-card">
                        <span class="stat-label">Pozitii totale</span>
                        <span class="stat-value">${fn:length(jobPostings)}</span>
                        <span class="stat-meta">Toate anunturile create din contul companiei.</span>
                    </div>
                    <div class="stat-card">
                        <span class="stat-label">Aprobate</span>
                        <span class="stat-value">${approvedCount}</span>
                        <span class="stat-meta">Anunturi vizibile studentilor in platforma.</span>
                    </div>
                    <div class="stat-card">
                        <span class="stat-label">In lucru</span>
                        <span class="stat-value">${pendingCount}</span>
                        <span class="stat-meta">Pozitii care mai asteapta moderarea administrativa.</span>
                    </div>
                </div>
            </div>
        </section>

        <c:if test="${not empty company}">
            <c:if test="${company.approvalStatus == 'PENDING'}">
                <div class="notice-strip notice-strip-warning">
                    <span>Contul companiei este in asteptarea aprobarii administratorului.</span>
                </div>
            </c:if>
            <c:if test="${company.approvalStatus == 'REJECTED'}">
                <div class="notice-strip notice-strip-danger">
                    <span>Contul companiei a fost respins. Contacteaza administratia pentru clarificari.</span>
                </div>
            </c:if>
            <c:if test="${company.approvalStatus == 'APPROVED'}">
                <div class="notice-strip notice-strip-success">
                    <span>Contul este aprobat. Pozitiile aprobate devin vizibile studentilor.</span>
                </div>
            </c:if>
        </c:if>

        <div class="action-grid">
            <div class="action-card">
                <div class="action-icon"><i class="bi bi-broadcast-pin"></i></div>
                <div>
                    <h3>Status vizibil</h3>
                    <p>Vezi imediat ce anunturi sunt deschise, aprobate sau in asteptare.</p>
                </div>
            </div>
            <div class="action-card">
                <div class="action-icon"><i class="bi bi-people"></i></div>
                <div>
                    <h3>Aplicanti mai usor de urmarit</h3>
                    <p>Fiecare pozitie ramane conectata direct la lista de candidati si la chat.</p>
                </div>
            </div>
            <div class="action-card">
                <div class="action-icon"><i class="bi bi-pencil-square"></i></div>
                <div>
                    <h3>Editare rapida</h3>
                    <p>Modificarile importante pot fi facute inline, fara sa parasesti lista de pozitii.</p>
                </div>
            </div>
        </div>

        <div class="row g-4">
            <div class="col-xl-5">
                <section class="surface-card h-100">
                    <div class="surface-card-body">
                        <div class="section-header">
                            <div>
                                <h2 class="section-title">Pozitie noua</h2>
                                <p class="section-copy">Formularul este impartit in blocuri logice pentru a fi mai usor de completat.</p>
                            </div>
                        </div>

                        <form method="post" action="${pageContext.request.contextPath}/CreateJob" enctype="multipart/form-data" class="form-grid mt-4">
                            <div class="form-grid form-grid-2">
                                <div>
                                    <label class="form-label fw-semibold">Titlu</label>
                                    <input type="text" name="title" class="form-control" required>
                                </div>
                                <div>
                                    <label class="form-label fw-semibold">Locatie</label>
                                    <input type="text" name="location" class="form-control" placeholder="Remote / Sibiu">
                                </div>
                            </div>

                            <div>
                                <label class="form-label fw-semibold">Skill-uri cautate</label>
                                <input type="text" name="skills" class="form-control" placeholder="Java, SQL, React">
                            </div>

                            <div class="form-shell">
                                <div class="form-section-title mb-3">Disponibilitate</div>
                                <div class="choice-row">
                                    <label class="choice-chip"><input type="checkbox" name="availability" value="Internship"><span>Internship</span></label>
                                    <label class="choice-chip"><input type="checkbox" name="availability" value="Part-time"><span>Part-time</span></label>
                                    <label class="choice-chip"><input type="checkbox" name="availability" value="Full-time"><span>Full-time</span></label>
                                </div>
                            </div>

                            <div class="form-shell">
                                <div class="form-section-title mb-3">Mod de lucru</div>
                                <div class="choice-row">
                                    <label class="choice-chip"><input type="checkbox" name="workMode" value="Remote"><span>Remote</span></label>
                                    <label class="choice-chip"><input type="checkbox" name="workMode" value="Onsite"><span>Onsite</span></label>
                                    <label class="choice-chip"><input type="checkbox" name="workMode" value="Hybrid"><span>Hybrid</span></label>
                                </div>
                            </div>

                            <div class="form-grid form-grid-2">
                                <div>
                                    <label class="form-label fw-semibold">Termen limita</label>
                                    <input type="date" name="deadline" class="form-control" required>
                                </div>
                                <div>
                                    <label class="form-label fw-semibold">Locuri maxime</label>
                                    <input type="number" name="maxStudents" class="form-control" min="1" value="1" required>
                                </div>
                                <div>
                                    <label class="form-label fw-semibold">An studiu vizat</label>
                                    <input type="number" name="targetStudyYear" class="form-control" min="1" max="6" placeholder="2 sau 3">
                                </div>
                                <div>
                                    <label class="form-label fw-semibold">Durata</label>
                                    <input type="number" name="internshipWeeks" class="form-control" min="1" value="8">
                                </div>
                            </div>

                            <div>
                                <label class="form-label fw-semibold">Banner optional</label>
                                <input type="file" name="bannerFile" class="form-control" accept="image/*">
                            </div>

                            <div>
                                <label class="form-label fw-semibold">Descriere</label>
                                <textarea name="description" rows="5" class="form-control" placeholder="Descrie responsabilitatile, stack-ul si ce fel de candidat cauti."></textarea>
                            </div>

                            <button class="btn btn-success" type="submit">Trimite pentru aprobare</button>
                        </form>
                    </div>
                </section>
            </div>

            <div class="col-xl-7">
                <section class="surface-card h-100">
                    <div class="surface-card-body">
                        <div class="section-header">
                            <div>
                                <h2 class="section-title">Pozitiile mele</h2>
                                <p class="section-copy">Fiecare card rezuma starea curenta si ofera editare rapida doar la nevoie.</p>
                            </div>
                            <span class="badge-soft badge-soft-neutral">Deschise: ${openCount}</span>
                        </div>

                        <c:choose>
                            <c:when test="${empty jobPostings}">
                                <div class="empty-state mt-4">
                                    <i class="bi bi-briefcase"></i>
                                    <p>Nu exista pozitii create inca. Completeaza formularul din stanga pentru a publica prima oportunitate.</p>
                                </div>
                            </c:when>

                            <c:otherwise>
                                <div class="list-stack mt-4">
                                    <c:forEach var="job" items="${jobPostings}">
                                        <article class="list-card">
                                            <div class="list-card-header">
                                                <div>
                                                    <h3 class="mb-1"><c:out value="${job.title}"/></h3>
                                                    <div class="job-meta">
                                                        <span><i class="bi bi-geo-alt"></i> <c:out value="${job.location}"/></span>
                                                        <span><i class="bi bi-calendar-event"></i> <c:out value="${job.deadline}"/></span>
                                                    </div>
                                                </div>

                                                <div class="d-flex flex-wrap gap-2">
                                                    <span class="badge-soft ${job.approvalStatus == 'APPROVED' ? 'badge-soft-success' : (job.approvalStatus == 'REJECTED' ? 'badge-soft-danger' : 'badge-soft-warning')}">
                                                        <c:out value="${job.approvalStatus}"/>
                                                    </span>
                                                    <span class="badge-soft ${job.status == 'OPEN' ? 'badge-soft-accent' : 'badge-soft-neutral'}">
                                                        <c:out value="${job.status}"/>
                                                    </span>
                                                </div>
                                            </div>

                                            <div class="d-flex flex-wrap gap-2 mt-3">
                                                <c:if test="${not empty job.availability}">
                                                    <span class="badge-soft badge-soft-info"><c:out value="${job.availability}"/></span>
                                                </c:if>
                                                <c:if test="${not empty job.workMode}">
                                                    <span class="badge-soft badge-soft-secondary"><c:out value="${job.workMode}"/></span>
                                                </c:if>
                                                <c:forEach var="skill" items="${fn:split(job.skills, ',')}">
                                                    <c:if test="${not empty fn:trim(skill)}">
                                                        <span class="badge-soft badge-soft-neutral"><c:out value="${fn:trim(skill)}"/></span>
                                                    </c:if>
                                                </c:forEach>
                                            </div>

                                            <div class="job-highlights mt-3">
                                                <div class="info-pill">
                                                    <span class="info-pill-label">Locuri</span>
                                                    <span class="info-pill-value"><c:out value="${job.maxStudents}"/></span>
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
                                                    <span class="info-pill-label">Stare curenta</span>
                                                    <span class="info-pill-value"><c:out value="${job.status}"/></span>
                                                </div>
                                            </div>

                                            <c:if test="${not empty job.bannerPath}">
                                                <div class="job-card-media mt-3">
                                                    <img src="${pageContext.request.contextPath}/JobBanner?jobId=${job.id}" alt="Banner ${job.title}" loading="lazy" decoding="async">
                                                </div>
                                            </c:if>

                                            <p class="job-description mt-3" style="white-space: pre-line;">
                                                <c:out value="${job.description}"/>
                                            </p>

                                            <div class="inline-actions mt-3">
                                                <a class="btn btn-outline-primary btn-sm" href="${pageContext.request.contextPath}/ViewApplicants?jobId=${job.id}">Aplicatii</a>
                                                <a class="btn btn-outline-dark btn-sm" href="${pageContext.request.contextPath}/JobDetails?jobId=${job.id}">Detalii</a>
                                                <form method="post" action="${pageContext.request.contextPath}/DeleteJob" class="m-0">
                                                    <input type="hidden" name="jobId" value="${job.id}">
                                                    <button class="btn btn-outline-danger btn-sm" onclick="return confirm('Stergi anuntul?')">Sterge</button>
                                                </form>
                                            </div>

                                            <details class="editor-details">
                                                <summary>Editare rapida</summary>

                                                <form method="post" action="${pageContext.request.contextPath}/EditJob" enctype="multipart/form-data" class="form-grid">
                                                    <input type="hidden" name="jobId" value="${job.id}">

                                                    <div class="form-grid form-grid-2">
                                                        <div>
                                                            <label class="form-label fw-semibold">Titlu</label>
                                                            <input type="text" name="title" class="form-control form-control-sm" value="${job.title}" placeholder="Titlu">
                                                        </div>
                                                        <div>
                                                            <label class="form-label fw-semibold">Locatie</label>
                                                            <input type="text" name="location" class="form-control form-control-sm" value="${job.location}" placeholder="Locatie">
                                                        </div>
                                                        <div>
                                                            <label class="form-label fw-semibold">Skill-uri</label>
                                                            <input type="text" name="skills" class="form-control form-control-sm" value="${job.skills}" placeholder="Skill-uri">
                                                        </div>
                                                        <div>
                                                            <label class="form-label fw-semibold">Status</label>
                                                            <select name="status" class="form-select form-select-sm">
                                                                <option value="OPEN" ${job.status == 'OPEN' ? 'selected="selected"' : ''}>OPEN</option>
                                                                <option value="CLOSED" ${job.status == 'CLOSED' ? 'selected="selected"' : ''}>CLOSED</option>
                                                            </select>
                                                        </div>
                                                        <div>
                                                            <label class="form-label fw-semibold">Locuri</label>
                                                            <input type="number" name="maxStudents" class="form-control form-control-sm" value="${job.maxStudents}" min="1">
                                                        </div>
                                                        <div>
                                                            <label class="form-label fw-semibold">An studiu</label>
                                                            <input type="number" name="targetStudyYear" class="form-control form-control-sm" value="${job.targetStudyYear}" min="1" max="6">
                                                        </div>
                                                        <div>
                                                            <label class="form-label fw-semibold">Durata</label>
                                                            <input type="number" name="internshipWeeks" class="form-control form-control-sm" value="${job.internshipWeeks}" min="1">
                                                        </div>
                                                        <div>
                                                            <label class="form-label fw-semibold">Deadline</label>
                                                            <input type="date" name="deadline" class="form-control form-control-sm" value="${job.deadline}" required>
                                                        </div>
                                                    </div>

                                                    <div class="form-shell">
                                                        <div class="form-section-title mb-3">Disponibilitate</div>
                                                        <div class="choice-row">
                                                            <label class="choice-chip"><input type="checkbox" name="availability" value="Internship" ${fn:contains(job.availability, 'Internship') ? 'checked' : ''}><span>Internship</span></label>
                                                            <label class="choice-chip"><input type="checkbox" name="availability" value="Part-time" ${fn:contains(job.availability, 'Part-time') ? 'checked' : ''}><span>Part-time</span></label>
                                                            <label class="choice-chip"><input type="checkbox" name="availability" value="Full-time" ${fn:contains(job.availability, 'Full-time') ? 'checked' : ''}><span>Full-time</span></label>
                                                        </div>
                                                    </div>

                                                    <div class="form-shell">
                                                        <div class="form-section-title mb-3">Mod de lucru</div>
                                                        <div class="choice-row">
                                                            <label class="choice-chip"><input type="checkbox" name="workMode" value="Remote" ${fn:contains(job.workMode, 'Remote') ? 'checked' : ''}><span>Remote</span></label>
                                                            <label class="choice-chip"><input type="checkbox" name="workMode" value="Onsite" ${fn:contains(job.workMode, 'Onsite') ? 'checked' : ''}><span>Onsite</span></label>
                                                            <label class="choice-chip"><input type="checkbox" name="workMode" value="Hybrid" ${fn:contains(job.workMode, 'Hybrid') ? 'checked' : ''}><span>Hybrid</span></label>
                                                        </div>
                                                    </div>

                                                    <div>
                                                        <label class="form-label fw-semibold">Banner nou</label>
                                                        <input type="file" name="bannerFile" class="form-control form-control-sm" accept="image/*">
                                                    </div>

                                                    <div>
                                                        <label class="form-label fw-semibold">Descriere</label>
                                                        <textarea name="description" class="form-control form-control-sm" rows="3"><c:out value="${job.description}"/></textarea>
                                                    </div>

                                                    <button class="btn btn-outline-secondary" type="submit">Salveaza si retrimite la aprobare</button>
                                                </form>
                                            </details>
                                        </article>
                                    </c:forEach>
                                </div>
                            </c:otherwise>
                        </c:choose>
                    </div>
                </section>
            </div>
        </div>
    </div>
</t:pageTemplate>
