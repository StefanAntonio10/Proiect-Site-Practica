<%@ page contentType="text/html; charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>

<c:set var="requestUri" value="${pageContext.request.requestURI}" />

<c:choose>
    <c:when test="${sessionScope.user.role eq 'ADMIN'}">
        <c:set var="dashboardLink" value="${pageContext.request.contextPath}/AdminDashboard" />
        <c:set var="dashboardCopy" value="Moderare, importuri si politici" />
        <c:set var="quickTitle" value="Control centralizat" />
        <c:set var="quickCopy" value="Gestionezi companii, deadline-uri si alocari dintr-un singur loc." />
        <c:set var="quickLink" value="${pageContext.request.contextPath}/AdminDashboard" />
        <c:set var="quickLabel" value="Deschide administrarea" />
    </c:when>
    <c:when test="${sessionScope.user.role eq 'STUDENT'}">
        <c:set var="dashboardLink" value="${pageContext.request.contextPath}/StudentDashboard" />
        <c:set var="dashboardCopy" value="Aplicatii, interviuri si progres" />
        <c:set var="quickTitle" value="Profil gata de aplicare" />
        <c:set var="quickCopy" value="Completeaza skill-urile, CV-ul si datele de contact pentru un flux mai rapid." />
        <c:set var="quickLink" value="${pageContext.request.contextPath}/StudentProfile" />
        <c:set var="quickLabel" value="Editeaza profilul" />
    </c:when>
    <c:otherwise>
        <c:set var="dashboardLink" value="${pageContext.request.contextPath}/CompanyDashboard" />
        <c:set var="dashboardCopy" value="Anunturi, candidati si feedback" />
        <c:set var="quickTitle" value="Pipeline mai clar" />
        <c:set var="quickCopy" value="Publica pozitii, verifica aprobarile si raspunde rapid studentilor interesati." />
        <c:set var="quickLink" value="${pageContext.request.contextPath}/CompanyProfile" />
        <c:set var="quickLabel" value="Vezi profilul companiei" />
    </c:otherwise>
</c:choose>

<div class="sidebar-shell">
    <a href="${pageContext.request.contextPath}/Listings" class="sidebar-brand">
        <span class="brand-mark">
            <img src="${pageContext.request.contextPath}/assets/images/logo.png" alt="PracticePal logo" decoding="async">
        </span>
        <span>
            <span class="sidebar-caption">Workspace</span>
            <h2 class="sidebar-title">PracticePal</h2>
            <p class="sidebar-copy">Minimal, rapid si orientat pe actiuni importante.</p>
        </span>
    </a>

    <div class="sidebar-section">
        <span class="sidebar-section-label">Navigare</span>

        <a href="${dashboardLink}" class="app-nav-link ${requestUri.contains('Dashboard') ? 'active' : ''}">
            <span class="app-nav-icon"><i class="bi bi-grid"></i></span>
            <span class="app-nav-copy">
                <strong>Dashboard</strong>
                <small>${dashboardCopy}</small>
            </span>
        </a>

        <a href="${pageContext.request.contextPath}/Listings"
           class="app-nav-link ${requestUri.contains('Listings') || requestUri.contains('JobDetails') ? 'active' : ''}">
            <span class="app-nav-icon"><i class="bi bi-briefcase"></i></span>
            <span class="app-nav-copy">
                <strong>Oportunitati</strong>
                <small>Filtre rapide, detalii si aplicare</small>
            </span>
        </a>

        <c:if test="${sessionScope.user.role ne 'ADMIN'}">
            <a href="${pageContext.request.contextPath}/Chat"
               class="app-nav-link ${requestUri.contains('Chat') ? 'active' : ''}">
                <span class="app-nav-icon"><i class="bi bi-chat-dots"></i></span>
                <span class="app-nav-copy">
                    <strong>Mesaje</strong>
                    <small>Conversatii directe si raspunsuri rapide</small>
                </span>
            </a>
        </c:if>

        <a href="${pageContext.request.contextPath}/Settings"
           class="app-nav-link ${requestUri.contains('Settings') ? 'active' : ''}">
            <span class="app-nav-icon"><i class="bi bi-sliders2"></i></span>
            <span class="app-nav-copy">
                <strong>Setari</strong>
                <small>Tema, preferinte si cont</small>
            </span>
        </a>
    </div>

    <div class="sidebar-quick">
        <span class="sidebar-section-label">Quick action</span>
        <h3>${quickTitle}</h3>
        <p>${quickCopy}</p>
        <a href="${quickLink}" class="btn btn-outline-primary w-100 mt-3">${quickLabel}</a>
    </div>

    <div class="sidebar-footer">
        <div class="profile-chip">
            <div class="profile-avatar">${fn:toUpperCase(fn:substring(sessionScope.user.name, 0, 1))}</div>
            <div class="profile-copy">
                <strong>${sessionScope.user.name}</strong>
                <small>${sessionScope.user.email}</small>
                <small>${sessionScope.user.role}</small>
            </div>
        </div>

        <div class="sidebar-actions">
            <a href="${pageContext.request.contextPath}/Settings" class="btn btn-outline-secondary">Setari</a>
            <a href="${pageContext.request.contextPath}/Logout" class="btn btn-outline-danger">Logout</a>
        </div>

        <button type="button" class="theme-toggle w-100 justify-content-center" data-theme-toggle aria-label="Comuta tema">
            <i class="bi bi-moon-stars"></i>
            <span data-theme-label>Tema</span>
        </button>
    </div>
</div>
