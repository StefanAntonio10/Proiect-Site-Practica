<%@ page contentType="text/html; charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="t" tagdir="/WEB-INF/tags" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>

<t:pageTemplate pageTitle="Aplicatii">
    <div class="page-shell page-shell-wide">
        <section class="hero-panel">
            <div class="hero-grid">
                <div class="page-intro">
                    <p class="eyebrow">Management candidati</p>
                    <h1 class="page-title">Aplicatii pentru <c:out value="${job.title}"/></h1>
                    <p class="page-subtitle">
                        Evaluezi candidatii, actualizezi statusul si ramai aproape de contextul pozitiei active.
                    </p>
                    <div class="page-actions">
                        <a href="${pageContext.request.contextPath}/CompanyDashboard" class="btn btn-outline-secondary">Inapoi la dashboard</a>
                        <a href="${pageContext.request.contextPath}/JobDetails?jobId=${job.id}" class="btn btn-primary">Detalii pozitie</a>
                    </div>
                </div>

                <div class="hero-stats">
                    <div class="stat-card">
                        <span class="stat-label">Aplicatii</span>
                        <span class="stat-value">${fn:length(jobApplicants)}</span>
                        <span class="stat-meta">Toate candidaturile inregistrate pentru aceasta pozitie.</span>
                    </div>
                    <div class="stat-card">
                        <span class="stat-label">Locuri ocupate</span>
                        <span class="stat-value"><c:out value="${acceptedCount}"/></span>
                        <span class="stat-meta">Raport actual fata de capacitatea maxima a pozitiei.</span>
                    </div>
                    <div class="stat-card">
                        <span class="stat-label">Capacitate</span>
                        <span class="stat-value"><c:out value="${job.maxStudents}"/></span>
                        <span class="stat-meta">Numarul total de studenti care pot fi acceptati.</span>
                    </div>
                </div>
            </div>
        </section>

        <section class="table-shell">
            <div class="table-toolbar">
                <div class="section-header">
                    <div>
                        <h2 class="section-title">Lista aplicanti</h2>
                        <p class="section-copy">Formularul de evaluare ramane disponibil direct in tabel pentru fiecare candidat.</p>
                    </div>
                </div>
            </div>

            <c:choose>
                <c:when test="${empty jobApplicants}">
                    <div class="surface-card-body">
                        <div class="empty-state">
                            <i class="bi bi-people"></i>
                            <p>Nu exista aplicatii pentru aceasta pozitie in acest moment.</p>
                        </div>
                    </div>
                </c:when>

                <c:otherwise>
                    <div class="table-responsive">
                        <table class="table align-middle">
                            <thead>
                            <tr>
                                <th>Student</th>
                                <th>Email</th>
                                <th>Mesaj</th>
                                <th>Status si evaluare</th>
                                <th>Aplicat la</th>
                                <th>Actiuni</th>
                            </tr>
                            </thead>
                            <tbody>
                            <c:forEach var="app" items="${jobApplicants}">
                                <tr>
                                    <td><c:out value="${app.student.fullName}"/></td>
                                    <td><c:out value="${app.student.email}"/></td>
                                    <td style="max-width: 240px; white-space: pre-line;"><c:out value="${app.coverLetter}"/></td>
                                    <td style="min-width: 320px;">
                                        <form method="post" action="${pageContext.request.contextPath}/UpdateApplicationStatus" class="form-grid mb-0">
                                            <input type="hidden" name="applicationId" value="${app.id}">
                                            <select name="status" class="form-select form-select-sm">
                                                <c:forEach var="status" items="${applicationStatuses}">
                                                    <option value="${status}" ${status == app.status ? 'selected' : ''}>${status}</option>
                                                </c:forEach>
                                            </select>
                                            <input type="text" name="interviewResult" class="form-control form-control-sm" placeholder="Rezultat interviu" value="${app.interviewResult}">
                                            <textarea name="interviewSummary" class="form-control form-control-sm" rows="2" placeholder="Rezumat interviu"><c:out value="${app.interviewSummary}"/></textarea>
                                            <input type="text" name="finalGrade" class="form-control form-control-sm" placeholder="Nota finala" value="${app.finalGrade}">
                                            <button type="submit" class="btn btn-sm btn-outline-primary">Salveaza</button>
                                        </form>
                                    </td>
                                    <td><c:out value="${fn:replace(fn:substring(app.appliedAt, 0, 19), 'T', ' ')}"/></td>
                                    <td>
                                        <div class="inline-actions">
                                            <a class="btn btn-sm btn-outline-primary" href="${pageContext.request.contextPath}/ApplicantProfile?userId=${app.student.id}">Profil</a>
                                            <a class="btn btn-sm btn-success" href="${pageContext.request.contextPath}/Chat?with=${app.student.id}">Contact</a>
                                        </div>
                                    </td>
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
