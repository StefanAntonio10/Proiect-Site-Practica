<%@ page contentType="text/html; charset=UTF-8" %>
<%@ taglib prefix="t" tagdir="/WEB-INF/tags" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>

<t:pageTemplate pageTitle="Admin Dashboard">
    <div class="page-shell page-shell-wide">
        <section class="hero-panel">
            <div class="hero-grid">
                <div class="page-intro">
                    <p class="eyebrow">Administrare centrala</p>
                    <h1 class="page-title">Controlezi moderarea, politicile si datele fara sa pierzi contextul.</h1>
                    <p class="page-subtitle">
                        Dashboard-ul admin este reorganizat pe zone functionale: utilizatori, aprobari, importuri,
                        tutoring si monitorizarea rezultatelor finale.
                    </p>

                    <div class="page-actions">
                        <a href="${pageContext.request.contextPath}/Listings" class="btn btn-primary">Vezi platforma publica</a>
                        <a href="${pageContext.request.contextPath}/Settings" class="btn btn-outline-secondary">Preferinte</a>
                    </div>
                </div>

                <div class="hero-stats">
                    <div class="stat-card">
                        <span class="stat-label">Utilizatori</span>
                        <span class="stat-value">${fn:length(users)}</span>
                        <span class="stat-meta">Toate conturile vizibile pentru administrare.</span>
                    </div>
                    <div class="stat-card">
                        <span class="stat-label">Companii pending</span>
                        <span class="stat-value">${fn:length(pendingCompanies)}</span>
                        <span class="stat-meta">Cereri care asteapta aprobare sau respingere.</span>
                    </div>
                    <div class="stat-card">
                        <span class="stat-label">Joburi pending</span>
                        <span class="stat-value">${fn:length(pendingJobs)}</span>
                        <span class="stat-meta">Pozitii noi care trebuie moderate.</span>
                    </div>
                </div>
            </div>
        </section>

        <c:if test="${not empty param.success}">
            <div class="notice-strip notice-strip-success">
                <span>
                    <c:choose>
                        <c:when test="${param.success == 'students_imported'}">Lista de studenti a fost importata.</c:when>
                        <c:when test="${param.success == 'grades_imported'}">Notele au fost importate.</c:when>
                        <c:when test="${param.success == 'tutoring_created'}">Pozitia de tutoring a fost creata.</c:when>
                        <c:when test="${param.success == 'tutoring_assigned'}">Studentul a fost asignat pe tutoring.</c:when>
                        <c:otherwise>Actiunea a fost finalizata.</c:otherwise>
                    </c:choose>
                </span>
            </div>
        </c:if>

        <c:if test="${not empty param.error}">
            <div class="notice-strip notice-strip-danger">
                <span>
                    <c:choose>
                        <c:when test="${param.error == 'missing_students_file'}">Selecteaza fisierul cu studenti.</c:when>
                        <c:when test="${param.error == 'invalid_students_file'}">Fisierul de studenti trebuie sa fie XLS sau XLSX.</c:when>
                        <c:when test="${param.error == 'students_import_failed'}">Importul studentilor a esuat.</c:when>
                        <c:when test="${param.error == 'missing_grades_file'}">Selecteaza fisierul cu note.</c:when>
                        <c:when test="${param.error == 'invalid_grades_file'}">Fisierul de note trebuie sa fie XLS sau XLSX.</c:when>
                        <c:when test="${param.error == 'grades_import_failed'}">Importul notelor a esuat.</c:when>
                        <c:otherwise>Actiunea nu a putut fi finalizata.</c:otherwise>
                    </c:choose>
                </span>
            </div>
        </c:if>

        <div class="action-grid">
            <div class="action-card">
                <div class="action-icon"><i class="bi bi-people"></i></div>
                <div>
                    <h3>Moderare mai rapida</h3>
                    <p>Companiile si joburile in asteptare sunt separate clar de restul administrarii.</p>
                </div>
            </div>
            <div class="action-card">
                <div class="action-icon"><i class="bi bi-file-earmark-arrow-up"></i></div>
                <div>
                    <h3>Import si export</h3>
                    <p>Fluxurile de date sunt grupate impreuna ca sa reduci pasii operationali.</p>
                </div>
            </div>
            <div class="action-card">
                <div class="action-icon"><i class="bi bi-diagram-3"></i></div>
                <div>
                    <h3>Vizibilitate</h3>
                    <p>Metricile principale apar de la inceput, fara sa cauti prin tabele mari.</p>
                </div>
            </div>
        </div>

        <section class="table-shell">
            <div class="table-toolbar">
                <div class="section-header">
                    <div>
                        <h2 class="section-title">Utilizatori inregistrati</h2>
                        <p class="section-copy">Lista completa cu rol, aprobare si actiuni de administrare.</p>
                    </div>
                </div>
            </div>

            <div class="table-responsive">
                <table class="table align-middle table-hover">
                    <thead>
                    <tr>
                        <th>Nume</th>
                        <th>Email</th>
                        <th>Rol</th>
                        <th>Aprobare</th>
                        <th class="text-end">Actiuni</th>
                    </tr>
                    </thead>
                    <tbody>
                    <c:forEach var="u" items="${users}">
                        <tr>
                            <td><c:out value="${u.fullName}"/></td>
                            <td><c:out value="${u.email}"/></td>
                            <td><span class="badge-soft badge-soft-neutral"><c:out value="${u.role}"/></span></td>
                            <td>
                                <span class="badge-soft ${u.approvalStatus == 'APPROVED' ? 'badge-soft-success' : (u.approvalStatus == 'REJECTED' ? 'badge-soft-danger' : 'badge-soft-warning')}">
                                    <c:out value="${u.approvalStatus}"/>
                                </span>
                            </td>
                            <td class="text-end">
                                <div class="inline-actions justify-content-end">
                                    <c:if test="${u.role == 'STUDENT'}">
                                        <a href="${pageContext.request.contextPath}/ApplicantProfile?userId=${u.id}" class="btn btn-sm btn-outline-primary">Profil</a>
                                    </c:if>
                                    <c:if test="${u.role == 'COMPANY'}">
                                        <a href="${pageContext.request.contextPath}/CompanyProfile?userId=${u.id}" class="btn btn-sm btn-outline-primary">Profil</a>
                                    </c:if>
                                    <c:if test="${u.email != sessionScope.user.email}">
                                        <form method="post" action="${pageContext.request.contextPath}/DeleteUser" class="m-0">
                                            <input type="hidden" name="userId" value="${u.id}">
                                            <button class="btn btn-sm btn-outline-danger" onclick="return confirm('Stergi utilizatorul?')">Sterge</button>
                                        </form>
                                    </c:if>
                                </div>
                            </td>
                        </tr>
                    </c:forEach>
                    </tbody>
                </table>
            </div>
        </section>

        <div class="row g-4">
            <div class="col-xl-6">
                <section class="surface-card h-100">
                    <div class="surface-card-body">
                        <div class="section-header">
                            <div>
                                <h2 class="section-title">Moderare conturi companie</h2>
                                <p class="section-copy">Aproba sau respinge rapid cererile noi.</p>
                            </div>
                            <span class="badge-soft badge-soft-neutral">${fn:length(pendingCompanies)} pending</span>
                        </div>

                        <c:choose>
                            <c:when test="${empty pendingCompanies}">
                                <div class="empty-state mt-4">
                                    <i class="bi bi-check2-all"></i>
                                    <p>Nu exista conturi companie in asteptare.</p>
                                </div>
                            </c:when>
                            <c:otherwise>
                                <div class="list-stack mt-4">
                                    <c:forEach var="company" items="${pendingCompanies}">
                                        <div class="list-card">
                                            <div class="list-card-header">
                                                <div>
                                                    <h3 class="mb-1"><c:out value="${company.fullName}"/></h3>
                                                    <div class="text-muted"><c:out value="${company.email}"/></div>
                                                </div>
                                                <div class="inline-actions">
                                                    <form method="post" action="${pageContext.request.contextPath}/ModerateCompanyApproval" class="m-0">
                                                        <input type="hidden" name="userId" value="${company.id}">
                                                        <input type="hidden" name="status" value="APPROVED">
                                                        <button class="btn btn-sm btn-success">Approve</button>
                                                    </form>
                                                    <form method="post" action="${pageContext.request.contextPath}/ModerateCompanyApproval" class="m-0">
                                                        <input type="hidden" name="userId" value="${company.id}">
                                                        <input type="hidden" name="status" value="REJECTED">
                                                        <button class="btn btn-sm btn-outline-danger">Reject</button>
                                                    </form>
                                                </div>
                                            </div>
                                        </div>
                                    </c:forEach>
                                </div>
                            </c:otherwise>
                        </c:choose>
                    </div>
                </section>
            </div>

            <div class="col-xl-6">
                <section class="surface-card h-100">
                    <div class="surface-card-body">
                        <div class="section-header">
                            <div>
                                <h2 class="section-title">Moderare pozitii companii</h2>
                                <p class="section-copy">Review rapid pentru anunturile noi sau modificate.</p>
                            </div>
                            <span class="badge-soft badge-soft-neutral">${fn:length(pendingJobs)} pending</span>
                        </div>

                        <c:choose>
                            <c:when test="${empty pendingJobs}">
                                <div class="empty-state mt-4">
                                    <i class="bi bi-check2-square"></i>
                                    <p>Nu exista pozitii in asteptare.</p>
                                </div>
                            </c:when>
                            <c:otherwise>
                                <div class="list-stack mt-4">
                                    <c:forEach var="job" items="${pendingJobs}">
                                        <div class="list-card">
                                            <div class="list-card-header">
                                                <div>
                                                    <h3 class="mb-1"><c:out value="${job.title}"/></h3>
                                                    <div class="job-meta">
                                                        <span><i class="bi bi-building"></i> <c:out value="${job.company.fullName}"/></span>
                                                        <span><i class="bi bi-geo-alt"></i> <c:out value="${job.location}"/></span>
                                                    </div>
                                                    <div class="text-muted mt-2">Locuri: <c:out value="${job.maxStudents}"/> | An: <c:out value="${job.targetStudyYear}"/></div>
                                                </div>
                                                <div class="inline-actions">
                                                    <form method="post" action="${pageContext.request.contextPath}/ModerateJobApproval" class="m-0">
                                                        <input type="hidden" name="jobId" value="${job.id}">
                                                        <input type="hidden" name="status" value="APPROVED">
                                                        <button class="btn btn-sm btn-success">Approve</button>
                                                    </form>
                                                    <form method="post" action="${pageContext.request.contextPath}/ModerateJobApproval" class="m-0">
                                                        <input type="hidden" name="jobId" value="${job.id}">
                                                        <input type="hidden" name="status" value="REJECTED">
                                                        <button class="btn btn-sm btn-outline-danger">Reject</button>
                                                    </form>
                                                </div>
                                            </div>
                                        </div>
                                    </c:forEach>
                                </div>
                            </c:otherwise>
                        </c:choose>
                    </div>
                </section>
            </div>
        </div>

        <div class="row g-4">
            <div class="col-lg-4">
                <section class="surface-card h-100">
                    <div class="surface-card-body">
                        <h2 class="section-title">Deadline global aplicari</h2>
                        <p class="section-copy mb-4">Daca este setat, studentii nu mai pot aplica dupa aceasta data.</p>
                        <form method="post" action="${pageContext.request.contextPath}/SetApplicationDeadline" class="form-grid">
                            <input type="date" name="applicationDeadline" class="form-control" value="${applicationDeadline}">
                            <button class="btn btn-primary" type="submit">Salveaza deadline</button>
                        </form>
                    </div>
                </section>
            </div>

            <div class="col-lg-4">
                <section class="surface-card h-100">
                    <div class="surface-card-body">
                        <h2 class="section-title">Import studenti</h2>
                        <p class="section-copy mb-4">Fisier Excel recomandat: B=email, C=nume, D=parola, E=an, F=nota departament.</p>
                        <form action="${pageContext.request.contextPath}/ImportStudents" method="post" enctype="multipart/form-data" class="form-grid">
                            <input type="file" name="studentsFile" class="form-control" accept=".xlsx,.xls" required>
                            <button type="submit" class="btn btn-primary">Import studenti</button>
                        </form>
                    </div>
                </section>
            </div>

            <div class="col-lg-4">
                <section class="surface-card h-100">
                    <div class="surface-card-body">
                        <h2 class="section-title">Import/Export note</h2>
                        <p class="section-copy mb-4">Import: A=email, B=nota finala, C=an studiu, D=nota departament.</p>
                        <form action="${pageContext.request.contextPath}/ImportGrades" method="post" enctype="multipart/form-data" class="form-grid mb-3">
                            <input type="file" name="gradesFile" class="form-control" accept=".xlsx,.xls" required>
                            <button type="submit" class="btn btn-primary">Import note</button>
                        </form>
                        <a href="${pageContext.request.contextPath}/ExportGrades" class="btn btn-outline-secondary w-100">Export CSV note finale</a>
                    </div>
                </section>
            </div>
        </div>

        <div class="row g-4">
            <div class="col-xl-6">
                <section class="surface-card h-100">
                    <div class="surface-card-body">
                        <div class="section-header">
                            <div>
                                <h2 class="section-title">Domenii companii autorizate</h2>
                                <p class="section-copy">Controlezi rapid ce domenii permit inregistrarea companiilor.</p>
                            </div>
                        </div>

                        <form action="${pageContext.request.contextPath}/AddCompany" method="post" class="inline-actions mt-4">
                            <input type="text" name="domain" class="form-control" placeholder="@company.com" required>
                            <button type="submit" class="btn btn-primary">Adauga domeniu</button>
                        </form>

                        <div class="list-stack mt-4">
                            <div class="list-card">
                                <div class="list-card-header">
                                    <div>
                                        <h3 class="mb-1">@ulbsibiu.ro</h3>
                                        <div class="text-muted">Domeniu implicit</div>
                                    </div>
                                    <span class="badge-soft badge-soft-success">Implicit</span>
                                </div>
                            </div>

                            <c:forEach var="d" items="${domains}">
                                <div class="list-card">
                                    <div class="list-card-header">
                                        <div>
                                            <h3 class="mb-1"><c:out value="${d.domain}"/></h3>
                                            <div class="text-muted">Domeniu adaugat manual</div>
                                        </div>
                                        <form action="${pageContext.request.contextPath}/DeleteDomain" method="post" class="m-0">
                                            <input type="hidden" name="domainId" value="${d.id}">
                                            <button type="submit" class="btn btn-sm btn-outline-danger" onclick="return confirm('Stergi domeniul?')">Sterge</button>
                                        </form>
                                    </div>
                                </div>
                            </c:forEach>
                        </div>
                    </div>
                </section>
            </div>

            <div class="col-xl-6">
                <section class="table-shell h-100">
                    <div class="table-toolbar">
                        <div class="section-header">
                            <div>
                                <h2 class="section-title">Statistica pozitii aprobate</h2>
                                <p class="section-copy">Distribuirea oportunitatilor pe ani de studiu.</p>
                            </div>
                        </div>
                    </div>

                    <c:choose>
                        <c:when test="${empty positionsByYear}">
                            <div class="surface-card-body">
                                <div class="empty-state">
                                    <i class="bi bi-bar-chart"></i>
                                    <p>Nu exista pozitii aprobate inca.</p>
                                </div>
                            </div>
                        </c:when>
                        <c:otherwise>
                            <div class="table-responsive">
                                <table class="table table-sm align-middle">
                                    <thead>
                                    <tr>
                                        <th>An studiu</th>
                                        <th>Numar pozitii</th>
                                    </tr>
                                    </thead>
                                    <tbody>
                                    <c:forEach var="entry" items="${positionsByYear}">
                                        <tr>
                                            <td><c:out value="${entry.key}"/></td>
                                            <td><c:out value="${entry.value}"/></td>
                                        </tr>
                                    </c:forEach>
                                    </tbody>
                                </table>
                            </div>
                        </c:otherwise>
                    </c:choose>
                </section>
            </div>
        </div>

        <section class="surface-card">
            <div class="surface-card-body">
                <div class="section-header">
                    <div>
                        <h2 class="section-title">Creeaza pozitii tutoring</h2>
                        <p class="section-copy">Pozitiile interne se creeaza separat, cu campurile strict necesare.</p>
                    </div>
                </div>

                <form method="post" action="${pageContext.request.contextPath}/CreateTutoringJob" class="form-grid mt-4">
                    <div class="form-grid form-grid-3">
                        <div>
                            <label class="form-label fw-semibold">Titlu</label>
                            <input type="text" name="title" class="form-control" required>
                        </div>
                        <div>
                            <label class="form-label fw-semibold">An studiu</label>
                            <input type="number" name="targetStudyYear" class="form-control" min="1" max="6">
                        </div>
                        <div>
                            <label class="form-label fw-semibold">Locuri</label>
                            <input type="number" name="maxStudents" class="form-control" min="1" value="1" required>
                        </div>
                        <div>
                            <label class="form-label fw-semibold">Durata</label>
                            <input type="number" name="internshipWeeks" class="form-control" min="1" value="8">
                        </div>
                        <div>
                            <label class="form-label fw-semibold">Deadline</label>
                            <input type="date" name="deadline" class="form-control">
                        </div>
                    </div>

                    <div>
                        <label class="form-label fw-semibold">Descriere</label>
                        <textarea name="description" class="form-control" rows="3"></textarea>
                    </div>

                    <button class="btn btn-success" type="submit">Creeaza pozitia</button>
                </form>
            </div>
        </section>

        <section class="table-shell">
            <div class="table-toolbar">
                <div class="section-header">
                    <div>
                        <h2 class="section-title">Studenti fara internship</h2>
                        <p class="section-copy">Cauta rapid si atribuie tutoring doar acolo unde este nevoie.</p>
                    </div>
                    <span class="badge-soft badge-soft-neutral">${fn:length(unassignedStudents)} in pagina curenta</span>
                </div>

                <form method="get" action="${pageContext.request.contextPath}/AdminDashboard" class="inline-actions mt-4">
                    <input type="text" class="form-control" name="studentsQuery" value="${studentsQuery}" placeholder="Cauta dupa nume sau email">
                    <button class="btn btn-outline-primary" type="submit">Cauta</button>
                </form>
            </div>

            <div class="table-responsive">
                <table class="table align-middle">
                    <thead>
                    <tr>
                        <th>Nume</th>
                        <th>Email</th>
                        <th>Alocare tutoring</th>
                    </tr>
                    </thead>
                    <tbody>
                    <c:forEach var="student" items="${unassignedStudents}">
                        <tr>
                            <td><c:out value="${student.fullName}"/></td>
                            <td><c:out value="${student.email}"/></td>
                            <td>
                                <form method="post" action="${pageContext.request.contextPath}/AssignTutoring" class="inline-actions">
                                    <input type="hidden" name="studentId" value="${student.id}">
                                    <select name="tutoringJobId" class="form-select form-select-sm" required>
                                        <option value="">Alege pozitie tutoring...</option>
                                        <c:forEach var="job" items="${tutoringJobs}">
                                            <option value="${job.id}">${job.title} (an ${job.targetStudyYear}, locuri ${job.maxStudents})</option>
                                        </c:forEach>
                                    </select>
                                    <button class="btn btn-sm btn-primary">Atribuie</button>
                                </form>
                            </td>
                        </tr>
                    </c:forEach>
                    </tbody>
                </table>
            </div>

            <c:if test="${studentsTotalPages > 1}">
                <div class="surface-card-body pt-0">
                    <nav class="d-flex flex-wrap align-items-center justify-content-center gap-3">
                        <a class="btn btn-outline-secondary ${!studentsHasPrev ? 'disabled' : ''}" href="${pageContext.request.contextPath}/AdminDashboard?studentsPage=${studentsPage - 1}&studentsQuery=${fn:escapeXml(studentsQuery)}">Pagina anterioara</a>
                        <span class="badge-soft badge-soft-neutral">Pagina ${studentsPage} din ${studentsTotalPages}</span>
                        <a class="btn btn-outline-secondary ${!studentsHasNext ? 'disabled' : ''}" href="${pageContext.request.contextPath}/AdminDashboard?studentsPage=${studentsPage + 1}&studentsQuery=${fn:escapeXml(studentsQuery)}">Pagina urmatoare</a>
                    </nav>
                </div>
            </c:if>
        </section>

        <section class="table-shell">
            <div class="table-toolbar">
                <div class="section-header">
                    <div>
                        <h2 class="section-title">Rezultate interviuri si note finale</h2>
                        <p class="section-copy">Monitorizare rapida pentru aplicatiile aflate in proces sau finalizate.</p>
                    </div>
                </div>
            </div>

            <div class="table-responsive">
                <table class="table table-sm align-middle">
                    <thead>
                    <tr>
                        <th>Student</th>
                        <th>Companie</th>
                        <th>Pozitie</th>
                        <th>Status</th>
                        <th>Rezultat interviu</th>
                        <th>Nota finala</th>
                    </tr>
                    </thead>
                    <tbody>
                    <c:forEach var="app" items="${monitoringApplications}">
                        <tr>
                            <td><c:out value="${app.student.fullName}"/></td>
                            <td><c:out value="${app.job.company.fullName}"/></td>
                            <td><c:out value="${app.job.title}"/></td>
                            <td><span class="badge-soft badge-soft-neutral"><c:out value="${app.status}"/></span></td>
                            <td><c:out value="${app.interviewResult}"/></td>
                            <td><c:out value="${app.finalGrade}"/></td>
                        </tr>
                    </c:forEach>
                    </tbody>
                </table>
            </div>
        </section>
    </div>
</t:pageTemplate>
