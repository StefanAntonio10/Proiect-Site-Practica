<%@ page contentType="text/html; charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<%@ taglib prefix="t" tagdir="/WEB-INF/tags" %>

<t:pageTemplate pageTitle="Job Listings">
    <div class="page-shell page-shell-wide">
        <section class="hero-panel">
            <div class="hero-grid">
                <div class="page-intro">
                    <p class="eyebrow">Oportunitati aprobate</p>
                    <h1 class="page-title">Gaseste practica potrivita fara sa te pierzi in detalii inutile.</h1>
                    <p class="page-subtitle">
                        Filtrele sunt concentrate pe ce conteaza in practica reala: skill, locatie, disponibilitate,
                        mod de lucru, deadline si informatie suficienta pentru a decide rapid.
                    </p>

                    <div class="filter-summary">
                        <c:choose>
                            <c:when test="${not empty query or not empty filterSkill or not empty filterLocation or not empty filterAvailability or not empty filterWorkMode}">
                                <c:if test="${not empty query}">
                                    <span class="filter-tag"><i class="bi bi-search"></i> ${query}</span>
                                </c:if>
                                <c:if test="${not empty filterSkill}">
                                    <span class="filter-tag"><i class="bi bi-stars"></i> Skill selectat</span>
                                </c:if>
                                <c:if test="${not empty filterLocation}">
                                    <span class="filter-tag"><i class="bi bi-geo-alt"></i> ${filterLocation}</span>
                                </c:if>
                                <c:if test="${not empty filterAvailability}">
                                    <span class="filter-tag"><i class="bi bi-clock"></i> ${filterAvailability}</span>
                                </c:if>
                                <c:if test="${not empty filterWorkMode}">
                                    <span class="filter-tag"><i class="bi bi-laptop"></i> ${filterWorkMode}</span>
                                </c:if>
                            </c:when>
                            <c:otherwise>
                                <span class="badge-soft badge-soft-neutral">Fara filtre active. Vezi toate pozitiile disponibile.</span>
                            </c:otherwise>
                        </c:choose>
                    </div>
                </div>

                <div class="hero-stats">
                    <div class="stat-card">
                        <span class="stat-label">Rezultate pe pagina</span>
                        <span class="stat-value">${fn:length(jobPostings)}</span>
                        <span class="stat-meta">Carduri compacte pentru scanare rapida si comparare usoara.</span>
                    </div>
                    <div class="stat-card">
                        <span class="stat-label">Paginare</span>
                        <span class="stat-value">${currentPage}/${totalPages}</span>
                        <span class="stat-meta">Rezultatele raman previzibile chiar si cand filtrele devin complexe.</span>
                    </div>
                    <div class="stat-card">
                        <span class="stat-label">Deadline global</span>
                        <span class="stat-value">${empty applicationDeadline ? 'Open' : applicationDeadline}</span>
                        <span class="stat-meta">Vezi imediat daca mai poti aplica in aceasta perioada.</span>
                    </div>
                </div>
            </div>
        </section>

        <c:if test="${not empty param.error}">
            <div class="notice-strip notice-strip-danger">
                <span>
                    <c:choose>
                        <c:when test="${param.error == 'global_deadline_passed'}">Perioada globala de aplicare a expirat.</c:when>
                        <c:when test="${param.error == 'deadline_passed'}">Deadline-ul pentru aceasta pozitie a expirat.</c:when>
                        <c:when test="${param.error == 'position_full'}">Pozitia este ocupata complet.</c:when>
                        <c:when test="${param.error == 'already_assigned'}">Ai deja o pozitie acceptata si nu mai poti aplica la alta.</c:when>
                        <c:otherwise>Actiunea nu a putut fi finalizata.</c:otherwise>
                    </c:choose>
                </span>
            </div>
        </c:if>

        <c:if test="${not empty param.success}">
            <div class="notice-strip notice-strip-success">
                <span>
                    <c:choose>
                        <c:when test="${param.success == 'applied'}">Aplicarea a fost inregistrata.</c:when>
                        <c:when test="${param.success == 'already_applied'}">Aplicatia exista deja pentru aceasta pozitie.</c:when>
                        <c:otherwise>Actiune finalizata cu succes.</c:otherwise>
                    </c:choose>
                </span>
            </div>
        </c:if>

        <section class="surface-card">
            <div class="surface-card-body">
                <div class="section-header">
                    <div>
                        <h2 class="section-title">Filtre rapide</h2>
                        <p class="section-copy">Cauta dupa text, restrange dupa skill si aplica doar criteriile care te ajuta cu adevarat.</p>
                    </div>
                    <a class="btn btn-outline-secondary" href="${pageContext.request.contextPath}/Listings">Reset filtre</a>
                </div>

                <form method="get" action="${pageContext.request.contextPath}/Listings" class="form-grid mt-4">
                    <div class="form-grid form-grid-3">
                        <div>
                            <label class="form-label fw-semibold">Cautare text</label>
                            <input type="text" name="q" value="${query}" class="form-control" placeholder="Titlu, companie, descriere sau skill">
                        </div>
                        <div>
                            <label class="form-label fw-semibold">Skill</label>
                            <select name="skill" class="form-select">
                                <option value="">Toate skill-urile</option>
                                <c:forEach var="skillOption" items="${skillOptions}">
                                    <option value="${fn:escapeXml(skillOption.value)}" ${skillOption.value == filterSkill ? 'selected' : ''}>
                                        <c:out value="${skillOption.label}"/>
                                    </option>
                                </c:forEach>
                            </select>
                        </div>
                        <div>
                            <label class="form-label fw-semibold">Locatie</label>
                            <input type="text" name="location" class="form-control" value="${filterLocation}" placeholder="Oras, tara sau remote">
                        </div>
                    </div>

                    <div class="form-grid form-grid-2">
                        <div class="form-shell">
                            <div class="form-section-title mb-3">Disponibilitate</div>
                            <div class="choice-row">
                                <label class="choice-chip">
                                    <input type="checkbox" name="availability" value="Internship" ${fn:contains(filterAvailability, 'Internship') ? 'checked' : ''}>
                                    <span>Internship</span>
                                </label>
                                <label class="choice-chip">
                                    <input type="checkbox" name="availability" value="Part-time" ${fn:contains(filterAvailability, 'Part-time') ? 'checked' : ''}>
                                    <span>Part-time</span>
                                </label>
                                <label class="choice-chip">
                                    <input type="checkbox" name="availability" value="Full-time" ${fn:contains(filterAvailability, 'Full-time') ? 'checked' : ''}>
                                    <span>Full-time</span>
                                </label>
                            </div>
                        </div>

                        <div class="form-shell">
                            <div class="form-section-title mb-3">Mod de lucru</div>
                            <div class="choice-row">
                                <label class="choice-chip">
                                    <input type="checkbox" name="workMode" value="Remote" ${fn:contains(filterWorkMode, 'Remote') ? 'checked' : ''}>
                                    <span>Remote</span>
                                </label>
                                <label class="choice-chip">
                                    <input type="checkbox" name="workMode" value="Onsite" ${fn:contains(filterWorkMode, 'Onsite') ? 'checked' : ''}>
                                    <span>Onsite</span>
                                </label>
                                <label class="choice-chip">
                                    <input type="checkbox" name="workMode" value="Hybrid" ${fn:contains(filterWorkMode, 'Hybrid') ? 'checked' : ''}>
                                    <span>Hybrid</span>
                                </label>
                            </div>
                        </div>
                    </div>

                    <div class="inline-actions">
                        <button class="btn btn-primary" type="submit">Aplica filtrele</button>
                        <span class="field-note">Poti combina mai multe criterii fara sa pierzi contextul din pagina curenta.</span>
                    </div>
                </form>
            </div>
        </section>

        <c:choose>
            <c:when test="${empty jobPostings}">
                <div class="empty-state">
                    <i class="bi bi-search-heart"></i>
                    <p>Nu exista rezultate pentru filtrele curente. Incearca o combinatie mai ampla sau reseteaza cautarea.</p>
                </div>
            </c:when>

            <c:otherwise>
                <section class="job-grid">
                    <c:forEach var="job" items="${jobPostings}">
                        <c:set var="expired" value="${expiredDeadlines[job.id]}"/>
                        <c:set var="nearDeadline" value="${nearDeadlines[job.id]}"/>

                        <article class="job-card">
                            <div class="job-card-media">
                                <c:choose>
                                    <c:when test="${not empty job.bannerPath}">
                                        <img src="${pageContext.request.contextPath}/JobBanner?jobId=${job.id}" alt="Banner ${job.title}" loading="lazy" decoding="async">
                                    </c:when>
                                    <c:otherwise>
                                        <div class="job-card-media-placeholder">
                                            <div>
                                                <span class="badge-soft badge-soft-neutral bg-transparent border border-light text-white mb-2">Practice track</span>
                                                <strong><c:out value="${job.company.fullName}"/></strong>
                                            </div>
                                            <i class="bi bi-briefcase fs-1"></i>
                                        </div>
                                    </c:otherwise>
                                </c:choose>
                            </div>

                            <div class="job-card-body">
                                <div class="d-flex flex-wrap justify-content-between align-items-start gap-3">
                                    <div>
                                        <h2 class="job-title"><c:out value="${job.title}"/></h2>
                                        <div class="job-meta mt-2">
                                            <span><i class="bi bi-building"></i> <c:out value="${job.company.fullName}"/></span>
                                            <span><i class="bi bi-geo-alt"></i> <c:out value="${job.location}"/></span>
                                            <span><i class="bi bi-calendar-event"></i> <c:out value="${job.deadline}"/></span>
                                        </div>
                                    </div>

                                    <div class="d-flex flex-column align-items-start align-items-sm-end gap-2">
                                        <c:if test="${nearDeadline && !expired}">
                                            <span class="badge-soft badge-soft-warning">Deadline aproape</span>
                                        </c:if>
                                        <c:if test="${expired}">
                                            <span class="badge-soft badge-soft-danger">Expirat</span>
                                        </c:if>
                                    </div>
                                </div>

                                <div class="d-flex flex-wrap gap-2">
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

                                <div class="job-highlights">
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
                                        <span class="info-pill-label">Status</span>
                                        <span class="info-pill-value">${expired ? 'Inchis' : 'Deschis'}</span>
                                    </div>
                                </div>

                                <p class="job-description" style="display: -webkit-box; -webkit-line-clamp: 5; -webkit-box-orient: vertical; overflow: hidden;">
                                    <c:out value="${job.description}"/>
                                </p>

                                <div class="job-footer">
                                    <div class="inline-actions">
                                        <a class="btn btn-outline-dark btn-sm" href="${pageContext.request.contextPath}/JobDetails?jobId=${job.id}">Detalii</a>
                                        <c:if test="${not empty sessionScope.user and sessionScope.user.role ne 'COMPANY'}">
                                            <a class="btn btn-outline-secondary btn-sm" href="${pageContext.request.contextPath}/CompanyProfile?userId=${job.company.id}">Companie</a>
                                        </c:if>
                                    </div>

                                    <c:if test="${sessionScope.user.role eq 'STUDENT'}">
                                        <c:choose>
                                            <c:when test="${not empty applicationStatuses[job.id]}">
                                                <div class="card-form">
                                                    <div class="d-flex flex-wrap gap-2 align-items-center">
                                                        <span class="badge-soft badge-soft-accent">Status: ${applicationStatuses[job.id]}</span>
                                                        <c:if test="${not empty interviewResults[job.id]}">
                                                            <span class="badge-soft badge-soft-neutral">Interviu: ${interviewResults[job.id]}</span>
                                                        </c:if>
                                                        <c:if test="${not empty finalGrades[job.id]}">
                                                            <span class="badge-soft badge-soft-success">Nota: ${finalGrades[job.id]}</span>
                                                        </c:if>
                                                    </div>
                                                </div>
                                            </c:when>
                                            <c:when test="${expired}">
                                                <div class="card-form">
                                                    <span class="badge-soft badge-soft-warning">Perioada de aplicare a expirat pentru aceasta pozitie.</span>
                                                </div>
                                            </c:when>
                                            <c:otherwise>
                                                <form method="post" action="${pageContext.request.contextPath}/ApplyJob" class="card-form">
                                                    <input type="hidden" name="jobId" value="${job.id}">
                                                    <label class="form-label fw-semibold" for="coverLetter-${job.id}">Mesaj optional catre companie</label>
                                                    <textarea id="coverLetter-${job.id}" name="coverLetter" class="form-control mb-3" rows="3" placeholder="Spune pe scurt de ce ti se potriveste rolul."></textarea>
                                                    <button class="btn btn-primary w-100" type="submit">Aplica acum</button>
                                                </form>
                                            </c:otherwise>
                                        </c:choose>
                                    </c:if>

                                    <c:if test="${sessionScope.user.role eq 'ADMIN'}">
                                        <form method="post" action="${pageContext.request.contextPath}/DeleteJob">
                                            <input type="hidden" name="jobId" value="${job.id}">
                                            <button type="submit" class="btn btn-outline-danger btn-sm" onclick="return confirm('Stergi acest anunt?')">Sterge anuntul</button>
                                        </form>
                                    </c:if>
                                </div>
                            </div>
                        </article>
                    </c:forEach>
                </section>
            </c:otherwise>
        </c:choose>

        <c:if test="${totalPages > 1}">
            <nav class="d-flex flex-wrap align-items-center justify-content-center gap-3" aria-label="Pagination">
                <form method="get" action="${pageContext.request.contextPath}/Listings" class="m-0">
                    <input type="hidden" name="page" value="${currentPage - 1}">
                    <input type="hidden" name="q" value="${query}">
                    <input type="hidden" name="skill" value="${filterSkill}">
                    <input type="hidden" name="location" value="${filterLocation}">
                    <c:if test="${fn:contains(filterAvailability, 'Internship')}"><input type="hidden" name="availability" value="Internship"></c:if>
                    <c:if test="${fn:contains(filterAvailability, 'Part-time')}"><input type="hidden" name="availability" value="Part-time"></c:if>
                    <c:if test="${fn:contains(filterAvailability, 'Full-time')}"><input type="hidden" name="availability" value="Full-time"></c:if>
                    <c:if test="${fn:contains(filterWorkMode, 'Remote')}"><input type="hidden" name="workMode" value="Remote"></c:if>
                    <c:if test="${fn:contains(filterWorkMode, 'Onsite')}"><input type="hidden" name="workMode" value="Onsite"></c:if>
                    <c:if test="${fn:contains(filterWorkMode, 'Hybrid')}"><input type="hidden" name="workMode" value="Hybrid"></c:if>
                    <button class="btn btn-outline-secondary" type="submit" ${!hasPrev ? 'disabled' : ''}>Pagina anterioara</button>
                </form>

                <span class="badge-soft badge-soft-neutral">Pagina ${currentPage} din ${totalPages}</span>

                <form method="get" action="${pageContext.request.contextPath}/Listings" class="m-0">
                    <input type="hidden" name="page" value="${currentPage + 1}">
                    <input type="hidden" name="q" value="${query}">
                    <input type="hidden" name="skill" value="${filterSkill}">
                    <input type="hidden" name="location" value="${filterLocation}">
                    <c:if test="${fn:contains(filterAvailability, 'Internship')}"><input type="hidden" name="availability" value="Internship"></c:if>
                    <c:if test="${fn:contains(filterAvailability, 'Part-time')}"><input type="hidden" name="availability" value="Part-time"></c:if>
                    <c:if test="${fn:contains(filterAvailability, 'Full-time')}"><input type="hidden" name="availability" value="Full-time"></c:if>
                    <c:if test="${fn:contains(filterWorkMode, 'Remote')}"><input type="hidden" name="workMode" value="Remote"></c:if>
                    <c:if test="${fn:contains(filterWorkMode, 'Onsite')}"><input type="hidden" name="workMode" value="Onsite"></c:if>
                    <c:if test="${fn:contains(filterWorkMode, 'Hybrid')}"><input type="hidden" name="workMode" value="Hybrid"></c:if>
                    <button class="btn btn-outline-secondary" type="submit" ${!hasNext ? 'disabled' : ''}>Pagina urmatoare</button>
                </form>
            </nav>
        </c:if>
    </div>
</t:pageTemplate>
