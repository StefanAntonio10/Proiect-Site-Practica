<%@ page contentType="text/html; charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<%@ taglib prefix="t" tagdir="/WEB-INF/tags" %>

<t:pageTemplate pageTitle="Profil Student">
    <style>
    @import url("https://fonts.googleapis.com/css2?family=Space+Grotesk:wght@400;500;600;700&display=swap");

    .student-profile-page {
        --ink: #1f2937;
        --muted: #6b7280;
        --accent: #0ea5e9;
        --accent-strong: #0284c7;
        --accent-soft: rgba(14, 165, 233, 0.12);
        --card: rgba(255, 255, 255, 0.9);
        --border: rgba(226, 232, 240, 0.9);
        align-self: stretch;
        width: 100%;
        min-height: 100%;
        font-family: "Space Grotesk", "Segoe UI", sans-serif;
        color: var(--ink);
    }

    .student-profile-page .profile-canvas {
        position: relative;
        min-height: 100%;
        padding: 32px 20px 56px;
        background: linear-gradient(135deg, #f5f7fb 0%, #eef5ff 45%, #fff5e9 100%);
        overflow: hidden;
    }

    .student-profile-page .profile-canvas::before {
        content: "";
        position: absolute;
        top: -140px;
        right: -140px;
        width: 320px;
        height: 320px;
        background: radial-gradient(circle at 30% 30%, rgba(14, 165, 233, 0.35), rgba(14, 165, 233, 0));
        opacity: 0.8;
    }

    .student-profile-page .profile-canvas::after {
        content: "";
        position: absolute;
        bottom: -170px;
        left: -130px;
        width: 360px;
        height: 360px;
        background: radial-gradient(circle at 30% 30%, rgba(249, 115, 22, 0.25), rgba(249, 115, 22, 0));
        opacity: 0.8;
    }

    .student-profile-page .profile-header {
        position: relative;
        z-index: 1;
        display: flex;
        flex-wrap: wrap;
        align-items: center;
        justify-content: space-between;
        gap: 16px;
        margin-bottom: 24px;
    }

    .student-profile-page .header-actions {
        display: flex;
        gap: 12px;
        align-items: center;
    }

    .student-profile-page .eyebrow {
        text-transform: uppercase;
        letter-spacing: 0.18em;
        font-size: 0.7rem;
        color: var(--muted);
        margin-bottom: 6px;
    }

    .student-profile-page .subtitle {
        color: var(--muted);
        max-width: 640px;
        margin: 0;
    }

    .student-profile-page .header-badge {
        display: inline-flex;
        align-items: center;
        gap: 8px;
        background: var(--accent-soft);
        color: #0369a1;
        padding: 8px 14px;
        border-radius: 999px;
        font-weight: 600;
        font-size: 0.85rem;
    }

    .student-profile-page .section-card {
        position: relative;
        z-index: 1;
        background: var(--card);
        border: 1px solid var(--border);
        border-radius: 20px;
        padding: 20px 22px;
        box-shadow: 0 12px 30px rgba(15, 23, 42, 0.08);
        animation: rise 0.7s ease both;
        animation-delay: calc(var(--i, 0) * 90ms);
    }


    .student-profile-page .section-title {
        font-size: 0.85rem;
        font-weight: 700;
        text-transform: uppercase;
        letter-spacing: 0.12em;
        color: #64748b;
        margin-bottom: 12px;
    }

    .student-profile-page .avatar-wrap {
        display: flex;
        gap: 16px;
        align-items: center;
    }

    .student-profile-page .avatar {
        width: 72px;
        height: 72px;
        border-radius: 50%;
        background: linear-gradient(135deg, #38bdf8, #fb923c);
        display: flex;
        align-items: center;
        justify-content: center;
        color: #fff;
        font-size: 1.8rem;
        flex-shrink: 0;
        overflow: hidden;
    }

    .student-profile-page .avatar img {
        width: 100%;
        height: 100%;
        object-fit: cover;
    }

    .student-profile-page .profile-name {
        font-size: 1.1rem;
        font-weight: 700;
        margin: 0;
    }

    .student-profile-page .profile-sub {
        color: var(--muted);
        font-size: 0.9rem;
        margin: 0;
    }

    .student-profile-page .status-line {
        display: flex;
        flex-wrap: wrap;
        align-items: center;
        gap: 8px;
        background: rgba(14, 165, 233, 0.12);
        color: #0f172a;
        border-radius: 14px;
        padding: 10px 14px;
        font-weight: 600;
        margin-bottom: 14px;
    }

    .student-profile-page .status-sep {
        opacity: 0.5;
    }

    .student-profile-page .info-list {
        display: flex;
        flex-direction: column;
        gap: 12px;
        margin-top: 14px;
    }

    .student-profile-page .info-item {
        display: flex;
        justify-content: space-between;
        gap: 12px;
        align-items: flex-start;
    }

    .student-profile-page .info-label {
        font-size: 0.75rem;
        text-transform: uppercase;
        letter-spacing: 0.08em;
        color: #94a3b8;
    }

    .student-profile-page .info-value {
        font-weight: 600;
        color: #0f172a;
        text-align: right;
    }

    .student-profile-page .info-grid.align-left .info-value {
        text-align: left;
    }

    .student-profile-page .info-grid {
        display: grid;
        grid-template-columns: repeat(2, minmax(0, 1fr));
        gap: 12px 16px;
    }

    .student-profile-page .text-block {
        white-space: pre-wrap;
        overflow-wrap: anywhere;
        word-break: break-word;
    }

    .student-profile-page .empty-note {
        color: #94a3b8;
        font-weight: 500;
    }

    .student-profile-page .skill-chips {
        display: flex;
        flex-wrap: wrap;
        gap: 8px;
    }

    .student-profile-page .skill-chip {
        background: #e0f2fe;
        color: #0369a1;
        padding: 6px 10px;
        border-radius: 999px;
        font-weight: 600;
        font-size: 0.8rem;
    }

    .student-profile-page .link-card {
        display: flex;
        flex-direction: column;
        gap: 8px;
        padding: 12px 14px;
        border-radius: 14px;
        border: 1px solid #e2e8f0;
        background: #f8fafc;
    }

    .student-profile-page .cv-existing {
        margin-top: 14px;
        padding: 12px 14px;
        border-radius: 14px;
        border: 1px solid #e2e8f0;
        background: #f8fafc;
        display: flex;
        align-items: center;
        justify-content: space-between;
        gap: 12px;
    }

    .student-profile-page .btn-primary {
        border: none;
        background: linear-gradient(135deg, #0ea5e9, #38bdf8);
        box-shadow: 0 12px 24px rgba(14, 165, 233, 0.3);
    }

    :root[data-bs-theme="dark"] .student-profile-page {
        --ink: #e2e8f0;
        --muted: #94a3b8;
        --accent-soft: rgba(56, 189, 248, 0.18);
        --card: rgba(15, 23, 42, 0.9);
        --border: rgba(51, 65, 85, 0.9);
    }

    :root[data-bs-theme="dark"] .student-profile-page .profile-canvas {
        background: linear-gradient(135deg, #0f172a 0%, #111827 45%, #1f2937 100%);
    }

    :root[data-bs-theme="dark"] .student-profile-page .profile-canvas::before {
        background: radial-gradient(circle at 30% 30%, rgba(14, 165, 233, 0.2), rgba(14, 165, 233, 0));
    }

    :root[data-bs-theme="dark"] .student-profile-page .profile-canvas::after {
        background: radial-gradient(circle at 30% 30%, rgba(249, 115, 22, 0.18), rgba(249, 115, 22, 0));
    }

    :root[data-bs-theme="dark"] .student-profile-page .header-badge {
        color: #bae6fd;
        background: rgba(14, 165, 233, 0.18);
    }

    :root[data-bs-theme="dark"] .student-profile-page .section-title {
        color: #94a3b8;
    }

    :root[data-bs-theme="dark"] .student-profile-page .status-line {
        background: rgba(14, 165, 233, 0.2);
        color: #e2e8f0;
    }

    :root[data-bs-theme="dark"] .student-profile-page .info-label,
    :root[data-bs-theme="dark"] .student-profile-page .empty-note {
        color: #94a3b8;
    }

    :root[data-bs-theme="dark"] .student-profile-page .info-value {
        color: #e2e8f0;
    }

    :root[data-bs-theme="dark"] .student-profile-page .skill-chip {
        background: rgba(14, 116, 144, 0.4);
        color: #bae6fd;
    }

    :root[data-bs-theme="dark"] .student-profile-page .link-card,
    :root[data-bs-theme="dark"] .student-profile-page .cv-existing {
        border-color: #334155;
        background: rgba(15, 23, 42, 0.7);
    }

    @keyframes rise {
        from {
            opacity: 0;
            transform: translateY(12px);
        }
        to {
            opacity: 1;
            transform: translateY(0);
        }
    }

    @media (max-width: 991px) {
        .student-profile-page .profile-canvas {
            padding: 24px 16px 40px;
        }

        .student-profile-page .profile-header {
            align-items: flex-start;
        }

        .student-profile-page .info-item {
            flex-direction: column;
            text-align: left;
        }

        .student-profile-page .info-value {
            text-align: left;
        }

        .student-profile-page .info-grid {
            grid-template-columns: 1fr;
        }
    }
    </style>

    <div class="student-profile-page">
        <div class="profile-canvas">
            <div class="container">
                <c:set var="profileOwnerName" value="${not empty student ? student.name : sessionScope.user.name}" />
                <c:set var="profileOwnerEmail" value="${not empty student ? student.email : sessionScope.user.email}" />
                <div class="profile-header">
                    <div>
                        <p class="eyebrow">Profil elev</p>
                        <h2 class="mb-2">Profilul meu</h2>
                        <p class="subtitle">Aceasta este varianta publica a profilului tau.</p>
                    </div>
                    <div class="header-actions">
                        <span class="header-badge">
                            <i class="bi bi-shield-check"></i>
                            Date controlate
                        </span>
                        <c:if test="${not empty sessionScope.user && sessionScope.user.role eq 'STUDENT'}">
                            <a href="${pageContext.request.contextPath}/StudentProfile" class="btn btn-primary px-3 py-2">
                                Editeaza profilul
                            </a>
                        </c:if>
                    </div>
                </div>

                <div class="row g-4">
                    <div class="col-lg-5">
                        <div class="section-card" style="--i: 1;">
                            <div class="section-title">Identitate vizuala</div>
                            <div class="avatar-wrap">
                                <div class="avatar">
                                    <c:choose>
                                        <c:when test="${not empty profile.profilePhotoName}">
                                            <img src="${pageContext.request.contextPath}/StudentPhoto?id=${profile.id}" alt="Poza profil" loading="lazy" decoding="async">
                                        </c:when>
                                        <c:otherwise>
                                            <i class="bi bi-person"></i>
                                        </c:otherwise>
                                    </c:choose>
                                </div>
                                <div>
                                    <p class="profile-name">
                                        <c:out value="${profile != null && not empty profile.displayName ? profile.displayName : profileOwnerName}" />
                                    </p>
                                    <p class="profile-sub">
                                        <c:choose>
                                            <c:when test="${not empty profile.age}">
                                                <c:out value="${profile.age}" /> ani
                                            </c:when>
                                            <c:otherwise>
                                                <span class="empty-note">Varsta necompletata</span>
                                            </c:otherwise>
                                        </c:choose>
                                    </p>
                                </div>
                            </div>

                            <div class="info-list">
                                <div class="info-item">
                                    <span class="info-label">Locatie</span>
                                    <span class="info-value">
                                        <c:choose>
                                            <c:when test="${not empty profile.city || not empty profile.country}">
                                                <c:out value="${profile.city}" />
                                                <c:if test="${not empty profile.city && not empty profile.country}">, </c:if>
                                                <c:out value="${profile.country}" />
                                            </c:when>
                                            <c:otherwise>
                                                <span class="empty-note">Necompletat</span>
                                            </c:otherwise>
                                        </c:choose>
                                    </span>
                                </div>
                                <div class="info-item">
                                    <span class="info-label">Nume afisat</span>
                                    <span class="info-value">
                                        <c:out value="${profile != null && not empty profile.displayName ? profile.displayName : profileOwnerName}" />
                                    </span>
                                </div>
                            </div>
                        </div>

                        <div class="section-card mt-4" style="--i: 2;">
                            <div class="section-title">Date de contact</div>
                            <div class="info-list">
                                <div class="info-item">
                                    <span class="info-label">Email facultate</span>
                                    <span class="info-value">
                                        <c:out value="${profileOwnerEmail}" />
                                    </span>
                                </div>
                                <div class="info-item">
                                    <span class="info-label">Email personal</span>
                                    <span class="info-value">
                                        <c:choose>
                                            <c:when test="${not empty profile.personalEmail}">
                                                <c:out value="${profile.personalEmail}" />
                                            </c:when>
                                            <c:otherwise>
                                                <span class="empty-note">Necompletat</span>
                                            </c:otherwise>
                                        </c:choose>
                                    </span>
                                </div>
                                <div class="info-item">
                                    <span class="info-label">Telefon</span>
                                    <span class="info-value">
                                        <c:choose>
                                            <c:when test="${not empty profile.phone}">
                                                <c:out value="${profile.phone}" />
                                            </c:when>
                                            <c:otherwise>
                                                <span class="empty-note">Necompletat</span>
                                            </c:otherwise>
                                        </c:choose>
                                    </span>
                                </div>
                            </div>
                        </div>

                        <div class="section-card mt-4" style="--i: 3;">
                            <div class="section-title">Despre mine</div>
                            <c:choose>
                                <c:when test="${not empty profile.bio}">
                                    <p class="mb-0 text-block"><c:out value="${profile.bio}" /></p>
                                </c:when>
                                <c:otherwise>
                                    <p class="empty-note mb-0">Nu ai adaugat inca o descriere.</p>
                                </c:otherwise>
                            </c:choose>
                        </div>

                    </div>

                    <div class="col-lg-7">
                            <div class="section-card" style="--i: 1;">
                            <div class="section-title">Statut profesional</div>
                            <c:choose>
                                <c:when test="${profile != null && (not empty profile.faculty || not empty profile.availability || not empty profile.workMode)}">
                                    <div class="status-line">
                                        <c:if test="${not empty profile.faculty}">
                                            <span>
                                                Student la: <strong>${profile.faculty}</strong>
                                                <c:if test="${not empty profile.specialization}"> - <strong>${profile.specialization}</strong></c:if>
                                                <c:if test="${not empty profile.studyCycle}"> - <strong>${profile.studyCycle}</strong></c:if>
                                                <c:if test="${not empty profile.studyYear}"> - An <strong>${profile.studyYear}</strong></c:if>
                                            </span>
                                        </c:if>
                                        <c:if test="${not empty profile.availability}">
                                            <c:if test="${not empty profile.faculty}"><span class="status-sep">|</span></c:if>
                                            <span>Disponibilitate: <strong>${profile.availability}</strong></span>
                                        </c:if>
                                        <c:if test="${not empty profile.workMode}">
                                            <c:if test="${not empty profile.faculty || not empty profile.availability}"><span class="status-sep">|</span></c:if>
                                            <span><strong>${profile.workMode}</strong></span>
                                        </c:if>
                                    </div>
                                </c:when>
                                <c:otherwise>
                                    <p class="empty-note mb-3">Completeaza statutul profesional pentru un profil mai bun.</p>
                                </c:otherwise>
                            </c:choose>

                            <div class="info-grid align-left">
                                <div>
                                    <span class="info-label">Facultate</span>
                                    <div class="info-value">
                                        <c:choose>
                                            <c:when test="${not empty profile.faculty}">
                                                <c:out value="${profile.faculty}" />
                                            </c:when>
                                            <c:otherwise><span class="empty-note">Necompletat</span></c:otherwise>
                                        </c:choose>
                                    </div>
                                </div>
                                <div>
                                    <span class="info-label">Specializare</span>
                                    <div class="info-value">
                                        <c:choose>
                                            <c:when test="${not empty profile.specialization}">
                                                <c:out value="${profile.specialization}" />
                                            </c:when>
                                            <c:otherwise><span class="empty-note">Necompletat</span></c:otherwise>
                                        </c:choose>
                                    </div>
                                </div>
                                <div>
                                    <span class="info-label">Ciclu</span>
                                    <div class="info-value">
                                        <c:choose>
                                            <c:when test="${not empty profile.studyCycle}">
                                                <c:out value="${profile.studyCycle}" />
                                            </c:when>
                                            <c:otherwise><span class="empty-note">Necompletat</span></c:otherwise>
                                        </c:choose>
                                    </div>
                                </div>
                                <div>
                                    <span class="info-label">An</span>
                                    <div class="info-value">
                                        <c:choose>
                                            <c:when test="${not empty profile.studyYear}">
                                                <c:out value="${profile.studyYear}" />
                                            </c:when>
                                            <c:otherwise><span class="empty-note">Necompletat</span></c:otherwise>
                                        </c:choose>
                                    </div>
                                </div>
                                <div>
                                    <span class="info-label">Disponibilitate</span>
                                    <div class="info-value">
                                        <c:choose>
                                            <c:when test="${not empty profile.availability}">
                                                <c:out value="${profile.availability}" />
                                            </c:when>
                                            <c:otherwise><span class="empty-note">Necompletat</span></c:otherwise>
                                        </c:choose>
                                    </div>
                                </div>
                                <div>
                                    <span class="info-label">Mod lucru</span>
                                    <div class="info-value">
                                        <c:choose>
                                            <c:when test="${not empty profile.workMode}">
                                                <c:out value="${profile.workMode}" />
                                            </c:when>
                                            <c:otherwise><span class="empty-note">Necompletat</span></c:otherwise>
                                        </c:choose>
                                    </div>
                                </div>
                            </div>
                        </div>

                        <div class="section-card mt-4" style="--i: 2;">
                            <div class="section-title">CV</div>
                            <c:choose>
                                <c:when test="${not empty profile.cvPath}">
                                    <div class="cv-existing">
                                        <div class="d-flex align-items-center gap-2">
                                            <i class="bi bi-file-earmark-pdf-fill text-danger"></i>
                                            <span class="fw-semibold">${profile.cvPath}</span>
                                        </div>
                                        <a href="${pageContext.request.contextPath}/DownloadCV?id=${profile.id}"
                                           class="btn btn-sm btn-outline-primary" target="_blank">
                                            <i class="bi bi-eye me-1"></i> Vezi CV
                                        </a>
                                    </div>
                                </c:when>
                                <c:otherwise>
                                    <p class="empty-note mb-0">Nu ai incarcat un CV.</p>
                                </c:otherwise>
                            </c:choose>
                        </div>

                        <div class="section-card mt-4" style="--i: 3;">
                            <div class="section-title">Aptitudini</div>
                            <c:choose>
                                <c:when test="${not empty profile.skills}">
                                    <div class="skill-chips">
                                        <c:forEach var="skill" items="${fn:split(profile.skills, ',')}">
                                            <c:if test="${not empty fn:trim(skill)}">
                                                <span class="skill-chip"><c:out value="${fn:trim(skill)}" /></span>
                                            </c:if>
                                        </c:forEach>
                                    </div>
                                </c:when>
                                <c:otherwise>
                                    <p class="empty-note mb-0">Nu sunt adaugate aptitudini.</p>
                                </c:otherwise>
                            </c:choose>
                        </div>

                        <div class="section-card mt-4" style="--i: 4;">
                            <div class="section-title">Link extern unic</div>
                            <div class="link-card">
                                <c:choose>
                                    <c:when test="${not empty profile.externalLinkUrl}">
                                        <span class="info-label">
                                            <c:out value="${profile.externalLinkType}" />
                                        </span>
                                        <a href="${profile.externalLinkUrl}" target="_blank" rel="noopener">
                                            <c:out value="${profile.externalLinkUrl}" />
                                        </a>
                                    </c:when>
                                    <c:otherwise>
                                        <span class="empty-note">Necompletat</span>
                                    </c:otherwise>
                                </c:choose>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>
</t:pageTemplate>
