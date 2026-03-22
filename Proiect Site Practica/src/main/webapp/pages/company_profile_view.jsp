<%@ page contentType="text/html; charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="t" tagdir="/WEB-INF/tags" %>

<t:pageTemplate pageTitle="Profil Companie">
    <style>
        @import url("https://fonts.googleapis.com/css2?family=Space+Grotesk:wght@400;500;600;700&display=swap");

        .company-profile-page {
            --ink: var(--app-ink);
            --muted: var(--app-muted);
            --accent: var(--app-accent);
            --accent-strong: var(--app-accent-strong);
            --accent-soft: var(--app-accent-soft);
            --card: var(--app-card);
            --border: var(--app-border);
            --surface: var(--app-surface);
            --canvas: var(--app-canvas);
            --glow-cool: var(--app-glow-cool);
            --glow-warm: var(--app-glow-warm);
            align-self: stretch;
            width: 100%;
            min-height: 100%;
            font-family: "Space Grotesk", "Segoe UI", sans-serif;
            color: var(--ink);
        }

        .company-profile-page .profile-canvas {
            position: relative;
            min-height: 100%;
            padding: 32px 20px 56px;
            background: var(--canvas);
            overflow: hidden;
        }

        .company-profile-page .profile-canvas::before {
            content: "";
            position: absolute;
            top: -140px;
            right: -140px;
            width: 320px;
            height: 320px;
            background: radial-gradient(circle at 30% 30%, var(--glow-cool), transparent);
            opacity: 0.8;
        }

        .company-profile-page .profile-canvas::after {
            content: "";
            position: absolute;
            bottom: -170px;
            left: -130px;
            width: 360px;
            height: 360px;
            background: radial-gradient(circle at 30% 30%, var(--glow-warm), transparent);
            opacity: 0.8;
        }

        .company-profile-page .profile-header {
            position: relative;
            z-index: 1;
            display: flex;
            flex-wrap: wrap;
            align-items: center;
            justify-content: space-between;
            gap: 16px;
            margin-bottom: 24px;
        }

        .company-profile-page .header-actions {
            display: flex;
            gap: 12px;
            align-items: center;
        }

        .company-profile-page .eyebrow {
            text-transform: uppercase;
            letter-spacing: 0.18em;
            font-size: 0.7rem;
            color: var(--muted);
            margin-bottom: 6px;
        }

        .company-profile-page .subtitle {
            color: var(--muted);
            max-width: 640px;
            margin: 0;
        }

        .company-profile-page .header-badge {
            display: inline-flex;
            align-items: center;
            gap: 8px;
            background: var(--accent-soft);
            color: var(--accent-strong);
            padding: 8px 14px;
            border-radius: 999px;
            font-weight: 600;
            font-size: 0.85rem;
        }

        .company-profile-page .section-card {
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

        .company-profile-page .section-card.highlight {
            border-color: var(--bs-primary-border-subtle);
            box-shadow: 0 16px 36px var(--app-accent-glow);
        }

        .company-profile-page .company-avatar {
            width: 72px;
            height: 72px;
            border-radius: 50%;
            background: linear-gradient(135deg, var(--accent), #fb923c);
            display: flex;
            align-items: center;
            justify-content: center;
            color: #fff;
            font-size: 1.7rem;
            flex-shrink: 0;
        }

        .company-profile-page .stat-chip {
            background: var(--surface);
            color: var(--ink);
            border: 1px solid var(--border);
            padding: 6px 10px;
            border-radius: 999px;
            font-weight: 600;
            font-size: 0.8rem;
        }

        .company-profile-page .job-list {
            display: flex;
            flex-direction: column;
            gap: 14px;
        }

        .company-profile-page .job-card {
            border-radius: 16px;
            border: 1px solid var(--border);
            padding: 14px 16px;
            background: var(--card);
            box-shadow: 0 10px 20px rgba(15, 23, 42, 0.05);
        }

        .company-profile-page .job-card img {
            max-height: 160px;
            object-fit: cover;
            width: 100%;
            border-radius: 12px;
            margin-bottom: 12px;
        }

        .company-profile-page .empty-note {
            color: var(--muted);
            font-weight: 500;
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
            .company-profile-page .profile-canvas {
                padding: 24px 16px 40px;
            }

            .company-profile-page .header-actions {
                width: 100%;
                justify-content: flex-start;
                flex-wrap: wrap;
            }
        }
    </style>

    <div class="company-profile-page">
        <div class="profile-canvas">
            <div class="container">
                <div class="profile-header">
                    <div>
                        <p class="eyebrow">Profil companie</p>
                        <h2 class="mb-2"><c:out value="${company.fullName}" /></h2>
                        <p class="subtitle">Toate anunturile publicate, active si inchise.</p>
                    </div>
                    <div class="header-actions">
                        <span class="header-badge">
                            <i class="bi bi-briefcase-fill"></i>
                            Total: <c:out value="${totalCount}" />
                        </span>
                        <a href="${pageContext.request.contextPath}${backLink}" class="btn btn-outline-secondary">
                            Inapoi
                        </a>
                    </div>
                </div>

                <div class="section-card highlight mb-4" style="--i: 1;">
                    <div class="d-flex flex-wrap align-items-center gap-3">
                        <div class="company-avatar">
                            <i class="bi bi-building"></i>
                        </div>
                        <div>
                            <h5 class="mb-1"><c:out value="${company.fullName}" /></h5>
                            <div class="text-muted small"><c:out value="${company.email}" /></div>
                        </div>
                        <div class="ms-auto d-flex flex-wrap gap-2">
                            <span class="stat-chip">Active: <c:out value="${openCount}" /></span>
                            <span class="stat-chip">Inchise: <c:out value="${closedCount}" /></span>
                        </div>
                    </div>
                </div>

                <div class="row g-4">
                    <div class="col-lg-6">
                        <div class="section-card" style="--i: 2;">
                            <div class="d-flex justify-content-between align-items-center mb-3">
                                <h5 class="mb-0 fw-bold">Anunturi active</h5>
                                <span class="badge bg-success"><c:out value="${openCount}" /></span>
                            </div>
                            <c:choose>
                                <c:when test="${empty openPostings}">
                                    <p class="empty-note mb-0">Nu exista anunturi active.</p>
                                </c:when>
                                <c:otherwise>
                                    <div class="job-list">
                                        <c:forEach var="job" items="${openPostings}">
                                            <div class="job-card">
                                                <c:if test="${not empty job.bannerPath}">
                                                    <img src="${pageContext.request.contextPath}/JobBanner?jobId=${job.id}" alt="Banner anunt" loading="lazy" decoding="async">
                                                </c:if>
                                                <div class="d-flex justify-content-between align-items-start mb-2">
                                                    <div>
                                                        <h6 class="fw-bold mb-1"><c:out value="${job.title}" /></h6>
                                                        <div class="text-muted small">
                                                            <c:choose>
                                                                <c:when test="${not empty job.location}">
                                                                    <c:out value="${job.location}" />
                                                                </c:when>
                                                                <c:otherwise>Locatie nedefinita</c:otherwise>
                                                            </c:choose>
                                                        </div>
                                                    </div>
                                                    <span class="badge bg-success">OPEN</span>
                                                </div>
                                                <p class="text-muted mb-0" style="white-space: pre-line;">
                                                    <c:choose>
                                                        <c:when test="${not empty job.description}">
                                                            <c:out value="${job.description}" />
                                                        </c:when>
                                                        <c:otherwise>Fara descriere.</c:otherwise>
                                                    </c:choose>
                                                </p>
                                            </div>
                                        </c:forEach>
                                    </div>
                                </c:otherwise>
                            </c:choose>
                        </div>
                    </div>

                    <div class="col-lg-6">
                        <div class="section-card" style="--i: 3;">
                            <div class="d-flex justify-content-between align-items-center mb-3">
                                <h5 class="mb-0 fw-bold">Anunturi inchise</h5>
                                <span class="badge bg-secondary"><c:out value="${closedCount}" /></span>
                            </div>
                            <c:choose>
                                <c:when test="${empty closedPostings}">
                                    <p class="empty-note mb-0">Nu exista anunturi inchise.</p>
                                </c:when>
                                <c:otherwise>
                                    <div class="job-list">
                                        <c:forEach var="job" items="${closedPostings}">
                                            <div class="job-card">
                                                <c:if test="${not empty job.bannerPath}">
                                                    <img src="${pageContext.request.contextPath}/JobBanner?jobId=${job.id}" alt="Banner anunt" loading="lazy" decoding="async">
                                                </c:if>
                                                <div class="d-flex justify-content-between align-items-start mb-2">
                                                    <div>
                                                        <h6 class="fw-bold mb-1"><c:out value="${job.title}" /></h6>
                                                        <div class="text-muted small">
                                                            <c:choose>
                                                                <c:when test="${not empty job.location}">
                                                                    <c:out value="${job.location}" />
                                                                </c:when>
                                                                <c:otherwise>Locatie nedefinita</c:otherwise>
                                                            </c:choose>
                                                        </div>
                                                    </div>
                                                    <span class="badge bg-secondary">CLOSED</span>
                                                </div>
                                                <p class="text-muted mb-0" style="white-space: pre-line;">
                                                    <c:choose>
                                                        <c:when test="${not empty job.description}">
                                                            <c:out value="${job.description}" />
                                                        </c:when>
                                                        <c:otherwise>Fara descriere.</c:otherwise>
                                                    </c:choose>
                                                </p>
                                            </div>
                                        </c:forEach>
                                    </div>
                                </c:otherwise>
                            </c:choose>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>
</t:pageTemplate>
