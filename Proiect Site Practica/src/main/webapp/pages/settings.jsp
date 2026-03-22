<%@ page contentType="text/html; charset=UTF-8" %>
<%@ taglib prefix="t" tagdir="/WEB-INF/tags" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<c:choose>
    <c:when test="${not empty sessionScope.user and sessionScope.user.role eq 'STUDENT'}">
        <c:set var="profileLink" value="${pageContext.request.contextPath}/StudentProfileView" />
        <c:set var="profileLabel" value="Vezi profilul de student" />
    </c:when>
    <c:when test="${not empty sessionScope.user and sessionScope.user.role eq 'COMPANY'}">
        <c:set var="profileLink" value="${pageContext.request.contextPath}/CompanyProfile" />
        <c:set var="profileLabel" value="Vezi profilul companiei" />
    </c:when>
    <c:when test="${not empty sessionScope.user and sessionScope.user.role eq 'ADMIN'}">
        <c:set var="profileLink" value="${pageContext.request.contextPath}/AdminDashboard" />
        <c:set var="profileLabel" value="Deschide administrarea" />
    </c:when>
</c:choose>

<t:pageTemplate pageTitle="Setari - PracticePal">
    <div class="page-shell page-shell-narrow">
        <section class="hero-panel">
            <div class="hero-grid">
                <div class="page-intro">
                    <p class="eyebrow">Preferinte personale</p>
                    <h1 class="page-title">Setari simple, efect imediat.</h1>
                    <p class="page-subtitle">
                        Personalizeaza felul in care folosesti platforma si pastreaza acces rapid la informatiile contului.
                    </p>
                </div>

                <div class="hero-stats">
                    <div class="stat-card">
                        <span class="stat-label">Status cont</span>
                        <span class="stat-value">${not empty sessionScope.user ? 'Activ' : 'Guest'}</span>
                        <span class="stat-meta">Poti reveni oricand aici pentru tema si scurtaturi utile.</span>
                    </div>
                </div>
            </div>
        </section>

        <div class="row g-4">
            <div class="col-lg-7">
                <section class="surface-card h-100">
                    <div class="surface-card-body">
                        <div class="section-header">
                            <div>
                                <h2 class="section-title">Aspect</h2>
                                <p class="section-copy">Comuta intre tema luminoasa si intunecata fara sa reincarci pagina.</p>
                            </div>
                            <div class="action-icon"><i class="bi bi-moon-stars"></i></div>
                        </div>

                        <div class="form-shell mt-4">
                            <div class="d-flex align-items-center justify-content-between gap-3 flex-wrap">
                                <div>
                                    <div class="fw-semibold">Tema aplicatiei</div>
                                    <div class="text-muted small">Alege varianta potrivita pentru lumina din jurul tau.</div>
                                </div>
                                <div class="form-check form-switch m-0">
                                    <input class="form-check-input" type="checkbox" id="darkModeToggle" data-theme-checkbox aria-label="Comuta tema">
                                </div>
                            </div>
                        </div>

                        <div id="themeStatus" class="field-note mt-3" aria-live="polite"></div>
                    </div>
                </section>
            </div>

            <div class="col-lg-5">
                <section class="surface-card h-100">
                    <div class="surface-card-body">
                        <h2 class="section-title">Cont</h2>
                        <p class="section-copy mb-4">Informatii rapide si acces catre zona principala a rolului tau.</p>

                        <div class="profile-chip">
                            <div class="profile-avatar">
                                <i class="bi bi-person"></i>
                            </div>
                            <div class="profile-copy">
                                <c:choose>
                                    <c:when test="${not empty sessionScope.user}">
                                        <strong>${sessionScope.user.name}</strong>
                                        <small>${sessionScope.user.email}</small>
                                        <small>${sessionScope.user.role}</small>
                                    </c:when>
                                    <c:otherwise>
                                        <strong>Nu esti conectat</strong>
                                        <small>Autentifica-te pentru a folosi toate functiile platformei.</small>
                                    </c:otherwise>
                                </c:choose>
                            </div>
                        </div>

                        <c:choose>
                            <c:when test="${not empty sessionScope.user}">
                                <div class="d-grid gap-2 mt-4">
                                    <a class="btn btn-outline-primary" href="${profileLink}">${profileLabel}</a>
                                    <a class="btn btn-outline-secondary" href="${pageContext.request.contextPath}/Listings">Vezi oportunitatile</a>
                                </div>
                            </c:when>
                            <c:otherwise>
                                <div class="d-grid gap-2 mt-4">
                                    <a class="btn btn-primary" href="${pageContext.request.contextPath}/Login">Conecteaza-te</a>
                                    <a class="btn btn-outline-secondary" href="${pageContext.request.contextPath}/Register">Creeaza cont</a>
                                </div>
                            </c:otherwise>
                        </c:choose>
                    </div>
                </section>
            </div>
        </div>
    </div>

    <script>
        (function() {
            const status = document.getElementById("themeStatus");

            function updateStatus(theme) {
                if (!status) {
                    return;
                }
                status.textContent = theme === "dark"
                        ? "Tema curenta: Intunecata"
                        : "Tema curenta: Luminoasa";
            }

            document.addEventListener("DOMContentLoaded", function() {
                if (window.PracticePalTheme) {
                    updateStatus(window.PracticePalTheme.getTheme());
                    window.PracticePalTheme.sync();
                }
            });

            document.addEventListener("mpp-theme-change", function(event) {
                updateStatus(event.detail.theme);
            });
        })();
    </script>
</t:pageTemplate>
