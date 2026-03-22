<%@tag description="base page template" pageEncoding="UTF-8"%>
<%@attribute name="pageTitle" required="true" type="java.lang.String"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<html lang="ro">
<head>
    <title>${pageTitle}</title>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <meta name="color-scheme" content="light dark">
    <meta name="csrf-token" content="${sessionScope.csrfToken}">
    <link rel="preconnect" href="https://cdn.jsdelivr.net">
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <script>
        (function() {
            const storageKey = "mpp-theme";
            let savedTheme = null;
            try {
                savedTheme = localStorage.getItem(storageKey);
            } catch (e) {
                savedTheme = null;
            }

            const prefersDark = window.matchMedia && window.matchMedia("(prefers-color-scheme: dark)").matches;
            const fallbackTheme = prefersDark ? "dark" : "light";
            const theme = (savedTheme === "dark" || savedTheme === "light") ? savedTheme : fallbackTheme;
            document.documentElement.setAttribute("data-bs-theme", theme);
        })();
    </script>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
    <link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Manrope:wght@400;500;600;700;800&family=Outfit:wght@500;600;700;800&display=swap">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/app-theme.css">
</head>

<body>
<a class="skip-link" href="#main-content">Sari la continut</a>

<c:choose>
    <c:when test="${not empty sessionScope.user}">
        <div class="app-shell">
            <aside class="app-sidebar d-none d-lg-block">
                <jsp:include page="/pages/menu.jsp" />
            </aside>

            <div class="offcanvas offcanvas-start app-offcanvas" tabindex="-1" id="mobileNavigation" aria-labelledby="mobileNavigationLabel">
                <div class="offcanvas-header">
                    <h5 class="offcanvas-title" id="mobileNavigationLabel">Navigare</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="offcanvas" aria-label="Close"></button>
                </div>
                <div class="offcanvas-body">
                    <jsp:include page="/pages/menu.jsp" />
                </div>
            </div>

            <div class="app-main">
                <header class="app-topbar">
                    <div class="d-flex align-items-center gap-3">
                        <button class="icon-btn d-lg-none" type="button" data-bs-toggle="offcanvas" data-bs-target="#mobileNavigation" aria-controls="mobileNavigation">
                            <i class="bi bi-list fs-5"></i>
                        </button>
                        <div class="topbar-copy">
                            <p class="topbar-kicker mb-0">PracticePal workspace</p>
                            <h1 class="topbar-title">${pageTitle}</h1>
                        </div>
                    </div>

                    <div class="topbar-actions">
                        <span class="badge badge-soft badge-soft-info">${sessionScope.user.role}</span>
                        <a href="${pageContext.request.contextPath}/Settings" class="nav-chip">
                            <i class="bi bi-sliders2"></i>
                            <span>Setari</span>
                        </a>
                        <button type="button" class="theme-toggle" data-theme-toggle aria-label="Comuta tema">
                            <i class="bi bi-moon-stars"></i>
                            <span data-theme-label>Tema</span>
                        </button>
                    </div>
                </header>

                <main id="main-content" class="content-area">
                    <div class="content-scroll">
                        <jsp:doBody/>
                    </div>
                </main>
            </div>
        </div>
    </c:when>

    <c:otherwise>
        <div class="public-shell">
            <header class="public-topbar">
                <a href="${pageContext.request.contextPath}/" class="brand-lockup">
                    <span class="brand-mark">
                        <img src="${pageContext.request.contextPath}/assets/images/logo.png" alt="PracticePal logo" decoding="async">
                    </span>
                    <span class="brand-text">
                        <strong>PracticePal</strong>
                        <span>Portal modern pentru practica</span>
                    </span>
                </a>

                <nav class="public-nav" aria-label="Public navigation">
                    <a href="${pageContext.request.contextPath}/" class="nav-chip">
                        <i class="bi bi-house-door"></i>
                        <span>Acasa</span>
                    </a>
                    <a href="${pageContext.request.contextPath}/Listings" class="nav-chip">
                        <i class="bi bi-briefcase"></i>
                        <span>Oportunitati</span>
                    </a>
                </nav>

                <div class="public-actions">
                    <button type="button" class="theme-toggle" data-theme-toggle aria-label="Comuta tema">
                        <i class="bi bi-moon-stars"></i>
                        <span data-theme-label>Tema</span>
                    </button>
                    <a href="${pageContext.request.contextPath}/Login" class="btn btn-outline-secondary">Login</a>
                    <a href="${pageContext.request.contextPath}/Register" class="btn btn-primary">Cont nou</a>
                </div>
            </header>

            <main id="main-content" class="content-area public-main">
                <div class="content-scroll">
                    <jsp:doBody/>
                </div>
            </main>
        </div>
    </c:otherwise>
</c:choose>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script>
    (function() {
        const storageKey = "mpp-theme";

        function getTheme() {
            return document.documentElement.getAttribute("data-bs-theme") || "light";
        }

        function syncThemeControls(theme) {
            document.querySelectorAll("[data-theme-label]").forEach(function(label) {
                label.textContent = theme === "dark" ? "Luminos" : "Intunecat";
            });

            document.querySelectorAll("[data-theme-toggle]").forEach(function(toggle) {
                toggle.setAttribute("aria-pressed", theme === "dark");
            });

            document.querySelectorAll("[data-theme-checkbox]").forEach(function(input) {
                input.checked = theme === "dark";
            });
        }

        function setTheme(theme) {
            document.documentElement.setAttribute("data-bs-theme", theme);
            try {
                localStorage.setItem(storageKey, theme);
            } catch (e) {
                // Ignore storage errors.
            }
            syncThemeControls(theme);
            document.dispatchEvent(new CustomEvent("mpp-theme-change", {
                detail: { theme: theme }
            }));
        }

        function toggleTheme() {
            setTheme(getTheme() === "dark" ? "light" : "dark");
        }

        function attachCsrfToken(form) {
            if (!form || (form.method || "").toUpperCase() !== "POST") {
                return;
            }

            const tokenMeta = document.querySelector("meta[name='csrf-token']");
            const token = tokenMeta ? tokenMeta.getAttribute("content") : "";
            if (!token || form.querySelector("input[name='_csrf']")) {
                return;
            }

            const csrfInput = document.createElement("input");
            csrfInput.type = "hidden";
            csrfInput.name = "_csrf";
            csrfInput.value = token;
            form.appendChild(csrfInput);
        }

        window.PracticePalTheme = {
            getTheme: getTheme,
            setTheme: setTheme,
            toggleTheme: toggleTheme,
            sync: function() { syncThemeControls(getTheme()); }
        };

        document.addEventListener("click", function(event) {
            const toggle = event.target.closest("[data-theme-toggle]");
            if (toggle) {
                event.preventDefault();
                toggleTheme();
            }

            const passwordToggle = event.target.closest("[data-password-toggle]");
            if (passwordToggle) {
                event.preventDefault();
                const target = document.querySelector(passwordToggle.getAttribute("data-password-toggle"));
                if (!target) {
                    return;
                }

                const nextType = target.type === "password" ? "text" : "password";
                target.type = nextType;
                passwordToggle.innerHTML = nextType === "password"
                        ? '<i class="bi bi-eye"></i>'
                        : '<i class="bi bi-eye-slash"></i>';
            }
        });

        document.addEventListener("change", function(event) {
            if (event.target.matches("[data-theme-checkbox]")) {
                setTheme(event.target.checked ? "dark" : "light");
            }
        });

        document.addEventListener("DOMContentLoaded", function() {
            syncThemeControls(getTheme());
            document.querySelectorAll("form").forEach(attachCsrfToken);
        });
    })();
</script>

<c:if test="${not empty sessionScope.user}">
    <script>
        (function() {
            const userId = "${sessionScope.user.id}";
            const host = window.location.host;
            const protocol = window.location.protocol === "https:" ? "wss://" : "ws://";
            const contextPath = "${pageContext.request.contextPath}";
            const socket = new WebSocket(protocol + host + contextPath + "/chat/" + userId);

            socket.onmessage = function(event) {
                const separatorIndex = event.data.indexOf(":");
                if (separatorIndex === -1) {
                    return;
                }

                const fromUserId = event.data.substring(0, separatorIndex);
                const messageContent = event.data.substring(separatorIndex + 1);

                let handled = false;
                if (typeof window.handleIncomingChatMessage === "function") {
                    try {
                        handled = window.handleIncomingChatMessage(fromUserId, messageContent) === true;
                    } catch (e) {
                        handled = false;
                    }
                }

                if (!handled) {
                    alert("Mesaj nou de la utilizatorul " + fromUserId + ":\n" + messageContent);
                }
            };

            window.sendChatMessage = function(receiverId, text) {
                if (socket.readyState === WebSocket.OPEN) {
                    socket.send(receiverId + ":" + text);
                }
            };
        })();
    </script>
</c:if>
</body>
</html>
