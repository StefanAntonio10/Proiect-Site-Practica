<%@ page contentType="text/html; charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<%@ taglib prefix="t" tagdir="/WEB-INF/tags" %>

<t:pageTemplate pageTitle="Profil Student">
    <style>
    @import url("https://fonts.googleapis.com/css2?family=Space+Grotesk:wght@400;500;600;700&display=swap");
    @import url("https://cdn.jsdelivr.net/npm/intl-tel-input@19.5.5/build/css/intlTelInput.min.css");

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

    .student-profile-page .section-card:focus-within {
        z-index: 5;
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

    .student-profile-page .hint {
        display: block;
        font-size: 0.75rem;
        color: #94a3b8;
        margin-top: 6px;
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

    .student-profile-page .form-label {
        font-weight: 600;
        color: #334155;
    }

    .student-profile-page .form-control,
    .student-profile-page .form-select {
        border-radius: 14px;
        border: 1px solid #e2e8f0;
        background: #fff;
        padding: 10px 12px;
        transition: border-color 0.2s ease, box-shadow 0.2s ease;
    }

    .student-profile-page .form-control:focus,
    .student-profile-page .form-select:focus {
        border-color: var(--accent-strong);
        box-shadow: 0 0 0 4px rgba(14, 165, 233, 0.15);
    }

    .student-profile-page .iti {
        width: 100%;
    }

    .student-profile-page .iti__country-list,
    .student-profile-page .iti__dropdown-content {
        z-index: 6;
    }

    .student-profile-page input[type="file"]::file-selector-button {
        border: none;
        background: #e2e8f0;
        color: #0f172a;
        padding: 8px 12px;
        border-radius: 10px;
        margin-right: 12px;
        font-weight: 600;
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

    .student-profile-page .action-bar {
        display: flex;
        flex-wrap: wrap;
        gap: 12px;
        margin-top: 18px;
    }

    .student-profile-page .btn-primary {
        border: none;
        background: linear-gradient(135deg, #0ea5e9, #38bdf8);
        box-shadow: 0 12px 24px rgba(14, 165, 233, 0.3);
    }

    .student-profile-page .btn-outline-secondary {
        border-radius: 14px;
        border-color: #cbd5e1;
        color: #475569;
    }

    .student-profile-page .btn-outline-secondary:hover {
        background: #f1f5f9;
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

    :root[data-bs-theme="dark"] .student-profile-page .form-label {
        color: #cbd5e1;
    }

    :root[data-bs-theme="dark"] .student-profile-page .form-control,
    :root[data-bs-theme="dark"] .student-profile-page .form-select {
        background: rgba(15, 23, 42, 0.8);
        border-color: #334155;
        color: #e2e8f0;
    }

    :root[data-bs-theme="dark"] .student-profile-page .form-control::placeholder {
        color: #94a3b8;
    }

    :root[data-bs-theme="dark"] .student-profile-page input[type="file"]::file-selector-button {
        background: #1f2937;
        color: #e2e8f0;
    }

    :root[data-bs-theme="dark"] .student-profile-page .cv-existing {
        border-color: #334155;
        background: rgba(15, 23, 42, 0.7);
    }

    :root[data-bs-theme="dark"] .student-profile-page .btn-outline-secondary {
        border-color: #475569;
        color: #e2e8f0;
    }

    :root[data-bs-theme="dark"] .student-profile-page .btn-outline-secondary:hover {
        background: #1f2937;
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
    }
    </style>

    <div class="student-profile-page">
        <div class="profile-canvas">
            <div class="container">
                <div class="profile-header">
                    <div>
                        <p class="eyebrow">Profil elev</p>
                        <h2 class="mb-2">Editeaza profilul tau</h2>
                        <p class="subtitle">Completeaza profilul pentru o prezentare clara in fata companiilor.</p>
                    </div>
                    <div class="header-badge">
                        <i class="bi bi-shield-check"></i>
                        <span>Date controlate</span>
                    </div>
                </div>

                <c:if test="${param.success}">
                    <div class="alert alert-success alert-dismissible fade show shadow-sm" role="alert">
                        <i class="bi bi-check-circle me-2"></i> Profilul a fost actualizat cu succes!
                        <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                    </div>
                </c:if>
                <c:if test="${param.error == 'invalid_email'}">
                    <div class="alert alert-danger alert-dismissible fade show shadow-sm" role="alert">
                        <i class="bi bi-exclamation-triangle me-2"></i> Email personal invalid. Foloseste formatul nume@domeniu.tld.
                        <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                    </div>
                </c:if>
                <c:if test="${param.error == 'invalid_photo'}">
                    <div class="alert alert-danger alert-dismissible fade show shadow-sm" role="alert">
                        <i class="bi bi-exclamation-triangle me-2"></i> Poza de profil trebuie sa fie JPG, PNG, GIF sau WEBP valid.
                        <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                    </div>
                </c:if>
                <c:if test="${param.error == 'invalid_cv'}">
                    <div class="alert alert-danger alert-dismissible fade show shadow-sm" role="alert">
                        <i class="bi bi-exclamation-triangle me-2"></i> CV-ul trebuie incarcat ca fisier PDF valid.
                        <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                    </div>
                </c:if>

                <form action="${pageContext.request.contextPath}/StudentProfile" method="post" enctype="multipart/form-data" class="profile-form">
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
                                    <div class="flex-grow-1">
                                        <label for="profilePhoto" class="form-label">Poza de profil</label>
                                        <input type="file" class="form-control" id="profilePhoto" name="profilePhoto" accept="image/*">
                                        <span class="hint">PNG, JPG, WEBP. Max 5MB.</span>
                                        <c:if test="${not empty profile.profilePhotoName}">
                                            <div class="small text-success mt-2">Poza existenta: <strong>${profile.profilePhotoName}</strong></div>
                                        </c:if>
                                    </div>
                                </div>

                                <div class="row g-3 mt-2">
                                    <div class="col-12">
                                        <label for="displayName" class="form-label">Nume afisat</label>
                                        <input type="text" class="form-control" id="displayName" name="displayName"
                                               value="${profile.displayName}" placeholder="${sessionScope.user.name}">
                                    </div>
                                    <div class="col-6">
                                        <label for="age" class="form-label">Varsta (optional)</label>
                                        <input type="number" class="form-control" id="age" name="age" min="0" max="120"
                                               value="${profile.age}">
                                    </div>
                                    <div class="col-6">
                                        <label for="city" class="form-label">Oras</label>
                                        <input type="text" class="form-control" id="city" name="city"
                                               value="${profile.city}" placeholder="Ex: Sibiu">
                                    </div>
                                    <div class="col-12">
                                        <label for="country" class="form-label">Tara</label>
                                        <input type="text" class="form-control" id="country" name="country"
                                               value="${profile.country}" placeholder="Ex: Romania">
                                    </div>
                                </div>
                            </div>

                            <div class="section-card mt-4" style="--i: 2;">
                                <div class="section-title">Date de contact</div>
                                <div class="row g-3">
                                    <div class="col-12">
                                        <label for="facultyEmail" class="form-label">Email facultate</label>
                                        <input type="email" class="form-control" id="facultyEmail" name="facultyEmail"
                                               value="${sessionScope.user.email}" readonly aria-readonly="true">
                                        <div class="form-text text-muted">Emailul folosit la autentificare.</div>
                                    </div>
                                    <div class="col-12">
                                        <label for="personalEmail" class="form-label">Email personal</label>
                                        <input type="email" class="form-control" id="personalEmail" name="personalEmail"
                                               value="${profile.personalEmail}" placeholder="exemplu@gmail.com"
                                               pattern="[^@]+@[^@]+\.[^@]+" title="Format: nume@domeniu.tld">
                                    </div>
                                    <div class="col-12">
                                        <label for="phone" class="form-label">Telefon</label>
                                        <input type="tel" class="form-control" id="phone" name="phone"
                                               value="${profile.phone}" placeholder="+40 7xx xxx xxx" autocomplete="tel">
                                    </div>
                                </div>
                            </div>

                            <div class="section-card mt-4" style="--i: 3;">
                                <div class="section-title">Despre mine</div>
                                <textarea class="form-control" id="bio" name="bio" rows="5"
                                          placeholder="Spune-ne cateva cuvinte despre tine...">${profile.bio}</textarea>
                            </div>

                        </div>

                        <div class="col-lg-7">
                            <div class="section-card mt-4" style="--i: 1;">
                                <div class="section-title">Statut profesional</div>
                                <c:if test="${profile != null && (not empty profile.faculty || not empty profile.availability || not empty profile.workMode)}">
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
                                </c:if>
                                <div class="row g-3">
                                    <div class="col-md-6">
                                        <label for="faculty" class="form-label">Student la (facultate)</label>
                                        <input type="text" class="form-control" id="faculty" name="faculty"
                                               value="${profile.faculty}" placeholder="Ex: Facultatea de Informatica">
                                    </div>
                                    <div class="col-md-3">
                                        <label for="studyCycle" class="form-label">Ciclu</label>
                                        <select class="form-select" id="studyCycle" name="studyCycle">
                                            <option value="">Alege...</option>
                                            <option value="Licenta" <c:if test="${profile.studyCycle == 'Licenta'}">selected</c:if>>Licenta</option>
                                            <option value="Master" <c:if test="${profile.studyCycle == 'Master'}">selected</c:if>>Master</option>
                                        </select>
                                    </div>
                                    <div class="col-md-3">
                                        <label for="studyYear" class="form-label">An</label>
                                        <input type="number" class="form-control" id="studyYear" name="studyYear" min="1" max="10"
                                               value="${profile.studyYear}">
                                    </div>
                                    <div class="col-12">
                                        <label for="specialization" class="form-label">Specializare</label>
                                        <input type="text" class="form-control" id="specialization" name="specialization"
                                               value="${profile.specialization}" placeholder="Ex: Informatica">
                                    </div>
                                    <div class="col-md-6">
                                        <label class="form-label">Disponibilitate</label>
                                        <div class="d-flex flex-column gap-2">
                                            <div class="form-check">
                                                <input class="form-check-input" type="checkbox" id="availabilityInternship" name="availability" value="Internship"
                                                       <c:if test="${not empty profile.availability && fn:contains(profile.availability, 'Internship')}">checked</c:if>>
                                                <label class="form-check-label" for="availabilityInternship">Internship</label>
                                            </div>
                                            <div class="form-check">
                                                <input class="form-check-input" type="checkbox" id="availabilityPartTime" name="availability" value="Part-time"
                                                       <c:if test="${not empty profile.availability && fn:contains(profile.availability, 'Part-time')}">checked</c:if>>
                                                <label class="form-check-label" for="availabilityPartTime">Part-time</label>
                                            </div>
                                            <div class="form-check">
                                                <input class="form-check-input" type="checkbox" id="availabilityFullTime" name="availability" value="Full-time"
                                                       <c:if test="${not empty profile.availability && fn:contains(profile.availability, 'Full-time')}">checked</c:if>>
                                                <label class="form-check-label" for="availabilityFullTime">Full-time</label>
                                    </div>
                                </div>
                                <div class="form-text text-muted">Poti selecta mai multe optiuni.</div>
                                    </div>
                                    <div class="col-md-6">
                                        <label class="form-label">Remote / onsite / hybrid</label>
                                        <div class="d-flex flex-column gap-2">
                                            <div class="form-check">
                                                <input class="form-check-input" type="checkbox" id="workModeRemote" name="workMode" value="Remote"
                                                       <c:if test="${not empty profile.workMode && fn:contains(profile.workMode, 'Remote')}">checked</c:if>>
                                                <label class="form-check-label" for="workModeRemote">Remote</label>
                                            </div>
                                            <div class="form-check">
                                                <input class="form-check-input" type="checkbox" id="workModeOnsite" name="workMode" value="Onsite"
                                                       <c:if test="${not empty profile.workMode && fn:contains(profile.workMode, 'Onsite')}">checked</c:if>>
                                                <label class="form-check-label" for="workModeOnsite">Onsite</label>
                                            </div>
                                            <div class="form-check">
                                                <input class="form-check-input" type="checkbox" id="workModeHybrid" name="workMode" value="Hybrid"
                                                       <c:if test="${not empty profile.workMode && fn:contains(profile.workMode, 'Hybrid')}">checked</c:if>>
                                                <label class="form-check-label" for="workModeHybrid">Hybrid</label>
                                            </div>
                                        </div>
                                        <div class="form-text text-muted">Poti selecta mai multe optiuni.</div>
                                    </div>
                                </div>
                            </div>

                            <div class="section-card mt-4" style="--i: 2;">
                                <div class="section-title">CV</div>
                                <label for="cvFile" class="form-label">Incarca CV (PDF)</label>
                                <input type="file" class="form-control" id="cvFile" name="cvFile" accept=".pdf">
                                <c:if test="${not empty profile.cvPath}">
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
                                </c:if>
                            </div>

                            <div class="section-card mt-4" style="--i: 3;">
                                <div class="section-title">Aptitudini</div>
                                <input type="text" class="form-control" id="skills" name="skills"
                                       value="${profile.skills}" placeholder="Ex: Java, SQL, Spring Boot, Git">
                                <div class="form-text text-muted">Separati aptitudinile prin virgula.</div>
                            </div>

                            <div class="section-card mt-4" style="--i: 4;">
                                <div class="section-title">Link extern unic</div>
                                <div class="row g-3">
                                    <div class="col-12">
                                        <label for="externalLinkType" class="form-label">Tip link</label>
                                        <select class="form-select" id="externalLinkType" name="externalLinkType">
                                            <option value="">Alege...</option>
                                            <option value="GitHub" <c:if test="${profile.externalLinkType == 'GitHub'}">selected</c:if>>GitHub</option>
                                            <option value="LinkedIn" <c:if test="${profile.externalLinkType == 'LinkedIn'}">selected</c:if>>LinkedIn</option>
                                            <option value="Portofoliu" <c:if test="${profile.externalLinkType == 'Portofoliu'}">selected</c:if>>Portofoliu</option>
                                        </select>
                                    </div>
                                    <div class="col-12">
                                        <label for="externalLinkUrl" class="form-label">URL</label>
                                        <input type="url" class="form-control" id="externalLinkUrl" name="externalLinkUrl"
                                               value="${profile.externalLinkUrl}" placeholder="https://">
                                    </div>
                                </div>
                            </div>

                            <div class="action-bar">
                                <button type="submit" class="btn btn-primary px-4 py-2">
                                    Salveaza modificarile
                                </button>
                                <a href="${pageContext.request.contextPath}/StudentDashboard" class="btn btn-outline-secondary px-4 py-2">
                                    Anuleaza
                                </a>
                            </div>
                        </div>
                    </div>
                </form>
            </div>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/intl-tel-input@19.5.5/build/js/intlTelInput.min.js"></script>
    <script>
    (function () {
        var phoneInput = document.getElementById("phone");
        if (!phoneInput || !window.intlTelInput) {
            return;
        }

        var iti = window.intlTelInput(phoneInput, {
            initialCountry: "ro",
            nationalMode: false,
            autoInsertDialCode: true,
            separateDialCode: false
        });
        var lastDialCode = iti.getSelectedCountryData().dialCode;

        function syncCountryFromValue() {
            var raw = (phoneInput.value || "").trim();
            if (raw.charAt(0) !== "+") {
                return;
            }
            var digits = raw.replace(/\D/g, "");
            if (!digits) {
                return;
            }
            var countries = iti.getCountryData();
            var bestMatch = null;
            for (var i = 0; i < countries.length; i++) {
                var country = countries[i];
                if (digits.indexOf(country.dialCode) === 0) {
                    if (!bestMatch || country.dialCode.length > bestMatch.dialCode.length) {
                        bestMatch = country;
                    }
                }
            }
            if (bestMatch) {
                iti.setCountry(bestMatch.iso2);
            }
        }

        function applyDialCode() {
            var dialCode = iti.getSelectedCountryData().dialCode;
            if (!dialCode) {
                return;
            }
            var current = (phoneInput.value || "").trim();
            if (!current || current === "+") {
                phoneInput.value = "+" + dialCode;
                lastDialCode = dialCode;
                return;
            }
            if (current.charAt(0) === "+") {
                var prefix = "+" + lastDialCode;
                if (current.indexOf(prefix) === 0) {
                    phoneInput.value = "+" + dialCode + current.slice(prefix.length);
                } else if (current.indexOf("+" + dialCode) !== 0) {
                    phoneInput.value = "+" + dialCode;
                }
            } else {
                phoneInput.value = "+" + dialCode + " " + current;
            }
            lastDialCode = dialCode;
        }

        syncCountryFromValue();
        lastDialCode = iti.getSelectedCountryData().dialCode;
        applyDialCode();

        phoneInput.addEventListener("countrychange", function () {
            applyDialCode();
        });
    })();

    </script>
</t:pageTemplate>
