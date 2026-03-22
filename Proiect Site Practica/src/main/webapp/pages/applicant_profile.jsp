<%@ page contentType="text/html; charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %> <%-- ACEASTA ESTE LINIA LIPSĂ --%>
<%@ taglib prefix="t" tagdir="/WEB-INF/tags" %>
<t:pageTemplate pageTitle="Profil aplicant">
    <div class="container py-4">
        <div class="row justify-content-center">
            <div class="col-lg-9">
                <div class="card shadow-sm border-0 rounded-4 overflow-hidden">
                        <%-- Header Profil --%>
                    <div class="card-header bg-white border-0 pt-4 px-4">
                        <div class="d-flex align-items-center gap-4">
                            <div class="avatar-holder">
                                <c:choose>
                                    <c:when test="${profile != null && not empty profile.profilePhotoName}">
                                        <img src="${pageContext.request.contextPath}/StudentPhoto?id=${profile.id}"
                                             alt="Poza profil" class="rounded-circle border shadow-sm"
                                             loading="lazy" decoding="async"
                                             style="width: 100px; height: 100px; object-fit: cover;">
                                    </c:when>
                                    <c:otherwise>
                                        <div class="rounded-circle bg-light d-flex align-items-center justify-content-center border"
                                             style="width: 100px; height: 100px;">
                                            <i class="bi bi-person text-secondary" style="font-size: 3rem;"></i>
                                        </div>
                                    </c:otherwise>
                                </c:choose>
                            </div>
                            <div>
                                <h2 class="fw-bold mb-1 text-dark">
                                    <c:out value="${not empty profile.displayName ? profile.displayName : student.name}" />
                                </h2>
                                <p class="text-primary fw-semibold mb-1">
                                    <i class="bi bi-mortarboard me-2"></i>
                                    <c:out value="${not empty profile.faculty ? profile.faculty : 'Student'}" />
                                </p>
                                <div class="text-muted small">
                                    <c:if test="${not empty profile.city}">
                                        <i class="bi bi-geo-alt me-1"></i> <c:out value="${profile.city}" />, <c:out value="${profile.country}" />
                                    </c:if>
                                    <c:if test="${profile.age > 0}">
                                        <span class="mx-2">|</span> <c:out value="${profile.age}" /> ani
                                    </c:if>
                                </div>
                            </div>
                        </div>
                    </div>

                    <div class="card-body px-4 pb-4">
                        <hr class="text-muted opacity-25">

                        <div class="row mt-4">
                                <%-- Coloana Stângă: Detalii Academice & Contact --%>
                            <div class="col-md-5 border-end">
                                <h6 class="text-uppercase text-primary fw-bold small mb-3">Educație & Status</h6>
                                <ul class="list-unstyled mb-4">
                                    <li class="mb-2"><strong>Specializare:</strong> <c:out value="${profile.specialization != null ? profile.specialization : 'N/A'}" /></li>
                                    <li class="mb-2"><strong>Ciclu/An:</strong> <c:out value="${profile.studyCycle}" /> - An <c:out value="${profile.studyYear}" /></li>
                                    <li class="mb-2"><strong>Disponibilitate:</strong> <span class="badge bg-info-subtle text-info"><c:out value="${profile.availability}" /></span></li>
                                    <li class="mb-2"><strong>Mod lucru:</strong> <span class="badge bg-secondary-subtle text-secondary"><c:out value="${profile.workMode}" /></span></li>
                                </ul>

                                <h6 class="text-uppercase text-primary fw-bold small mb-3">Contact</h6>
                                <p class="mb-1 small text-muted">Email instituțional:</p>
                                <p class="fw-semibold mb-3"><c:out value="${student.email}" /></p>

                                <c:if test="${not empty profile.personalEmail}">
                                    <p class="mb-1 small text-muted">Email personal:</p>
                                    <p class="fw-semibold mb-3"><c:out value="${profile.personalEmail}" /></p>
                                </c:if>

                                <c:if test="${not empty profile.phone}">
                                    <p class="mb-1 small text-muted">Telefon:</p>
                                    <p class="fw-semibold"><c:out value="${profile.phone}" /></p>
                                </c:if>
                            </div>

                                <%-- Coloana Dreaptă: Bio & Skills --%>
                            <div class="col-md-7 ps-md-4">
                                <h6 class="text-uppercase text-primary fw-bold small mb-3">Despre Student</h6>
                                <p class="text-secondary" style="white-space: pre-line;"><c:out value="${not empty profile.bio ? profile.bio : 'Studentul nu a adăugat un bio.'}" /></p>

                                <h6 class="text-uppercase text-primary fw-bold small mb-3 mt-4">Aptitudini (Skills)</h6>
                                <div class="d-flex flex-wrap gap-2 mb-4">
                                    <c:forEach var="skill" items="${fn:split(profile.skills, ',')}">
                                        <span class="badge bg-light text-dark border"><c:out value="${fn:trim(skill)}" /></span>
                                    </c:forEach>
                                </div>

                                    <%-- Secțiune CV --%>
                                <c:if test="${not empty profile.cvPath}">
                                    <div class="p-3 border rounded-3 bg-light d-flex justify-content-between align-items-center">
                                        <div class="d-flex align-items-center">
                                            <i class="bi bi-file-earmark-pdf-fill text-danger fs-3 me-3"></i>
                                            <div>
                                                <p class="mb-0 fw-bold small text-dark">Curriculum Vitae</p>
                                                <p class="mb-0 text-muted tiny"><c:out value="${profile.cvPath}" /></p>
                                            </div>
                                        </div>
                                        <a class="btn btn-primary btn-sm px-4 rounded-pill"
                                           href="${pageContext.request.contextPath}/DownloadCV?id=${profile.id}" target="_blank">
                                            Descarcă PDF
                                        </a>
                                    </div>
                                </c:if>
                            </div>
                        </div>

                        <div class="mt-5 d-flex gap-2">
                            <a class="btn btn-outline-secondary px-4 rounded-pill" href="${pageContext.request.contextPath}/CompanyDashboard">
                                <i class="bi bi-arrow-left me-2"></i>Înapoi
                            </a>
                            <c:if test="${sessionScope.user.role eq 'COMPANY'}">
                                <a class="btn btn-primary px-4 rounded-pill" href="${pageContext.request.contextPath}/Chat?with=${student.id}">
                                    <i class="bi bi-chat-dots me-2"></i>Contactează (Chat)
                                </a>
                            </c:if>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>
</t:pageTemplate>
