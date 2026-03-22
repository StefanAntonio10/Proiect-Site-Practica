<%@ page contentType="text/html; charset=UTF-8" %>
<%@ taglib prefix="t" tagdir="/WEB-INF/tags" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<t:pageTemplate pageTitle="Sign Up - PracticePal">
    <div class="auth-layout">
        <section class="auth-showcase">
            <div>
                <p class="auth-kicker">Cont nou</p>
                <h1 class="auth-title">Configurezi contul o singura data si lucrezi mai simplu dupa.</h1>
            </div>

            <p class="auth-copy">
                Noul flux de inregistrare este mai clar, cu pasi putini si feedback imediat.
                Odata intrat in platforma, fiecare rol vede un dashboard adaptat nevoilor lui.
            </p>

            <ul class="auth-benefits">
                <li class="auth-benefit">
                    <span class="auth-benefit-icon"><i class="bi bi-person-badge"></i></span>
                    <div>Studentii isi construiesc profilul si aplica direct la oportunitatile relevante.</div>
                </li>
                <li class="auth-benefit">
                    <span class="auth-benefit-icon"><i class="bi bi-building"></i></span>
                    <div>Companiile obtin un spatiu dedicat pentru publicare, selectie si comunicare.</div>
                </li>
                <li class="auth-benefit">
                    <span class="auth-benefit-icon"><i class="bi bi-shield-lock"></i></span>
                    <div>Accesul ramane controlat prin domenii aprobate si moderare administrativa.</div>
                </li>
            </ul>
        </section>

        <section class="auth-card">
            <div class="auth-card-header">
                <p class="eyebrow">Inregistrare</p>
                <h2 class="auth-card-title">Creeaza contul</h2>
                <p class="auth-card-subtitle">Completeaza datele de baza. Restul personalizarii se face apoi din dashboard.</p>
            </div>

            <c:if test="${param.error == 'invalid_email'}">
                <div class="alert alert-danger mb-0" role="alert">Adresa de email este invalida.</div>
            </c:if>
            <c:if test="${param.error == 'unauthorized'}">
                <div class="alert alert-danger mb-0" role="alert">Domeniul de email nu este autorizat.</div>
            </c:if>
            <c:if test="${param.error == 'password_mismatch'}">
                <div class="alert alert-danger mb-0" role="alert">Parolele nu coincid.</div>
            </c:if>

            <form id="signupForm" action="${pageContext.request.contextPath}/Register" method="post" class="form-grid" novalidate>
                <div>
                    <label class="form-label fw-semibold" for="fullName">Nume complet</label>
                    <input type="text"
                           class="form-control"
                           id="fullName"
                           name="name"
                           placeholder="Nume complet"
                           autocomplete="name"
                           required>
                </div>

                <div>
                    <label class="form-label fw-semibold" for="email">Adresa de email</label>
                    <input type="email"
                           class="form-control"
                           id="email"
                           name="email"
                           placeholder="name@example.com"
                           autocomplete="email"
                           required>
                    <div class="field-note">Rolul si accesul pot depinde de domeniul de email autorizat.</div>
                </div>

                <div>
                    <label class="form-label fw-semibold" for="password">Parola</label>
                    <div class="input-group">
                        <input type="password"
                               class="form-control"
                               id="password"
                               name="password"
                               placeholder="Parola"
                               autocomplete="new-password"
                               required>
                        <button class="btn btn-outline-secondary" type="button" data-password-toggle="#password" aria-label="Arata sau ascunde parola">
                            <i class="bi bi-eye"></i>
                        </button>
                    </div>
                </div>

                <div>
                    <label class="form-label fw-semibold" for="confirmPassword">Confirma parola</label>
                    <div class="input-group">
                        <input type="password"
                               class="form-control"
                               id="confirmPassword"
                               name="confirmPassword"
                               placeholder="Confirma parola"
                               autocomplete="new-password"
                               required>
                        <button class="btn btn-outline-secondary" type="button" data-password-toggle="#confirmPassword" aria-label="Arata sau ascunde confirmarea parolei">
                            <i class="bi bi-eye"></i>
                        </button>
                    </div>
                    <div id="passwordStatus" class="password-inline-status"></div>
                </div>

                <button id="signupSubmit" class="btn btn-primary btn-lg w-100" type="submit">Inregistreaza-te</button>
            </form>

            <p class="mb-0 text-muted">
                Ai deja cont?
                <a href="${pageContext.request.contextPath}/Login" class="inline-link">Autentifica-te</a>
            </p>
        </section>
    </div>

    <script>
        (function() {
            const form = document.getElementById("signupForm");
            const password = document.getElementById("password");
            const confirmPassword = document.getElementById("confirmPassword");
            const status = document.getElementById("passwordStatus");
            const submitButton = document.getElementById("signupSubmit");

            function syncPasswordState() {
                const pass = password.value;
                const confirm = confirmPassword.value;

                status.className = "password-inline-status";

                if (!pass && !confirm) {
                    status.textContent = "Alege o parola pe care o poti retine usor, dar care sa fie sigura.";
                    submitButton.disabled = false;
                    return true;
                }

                if (pass === confirm) {
                    status.textContent = "Parolele coincid.";
                    status.classList.add("is-valid");
                    submitButton.disabled = false;
                    return true;
                }

                status.textContent = "Parolele nu coincid inca.";
                status.classList.add("is-invalid");
                submitButton.disabled = true;
                return false;
            }

            password.addEventListener("input", syncPasswordState);
            confirmPassword.addEventListener("input", syncPasswordState);

            form.addEventListener("submit", function(event) {
                if (!syncPasswordState()) {
                    event.preventDefault();
                    confirmPassword.focus();
                }
            });

            syncPasswordState();
        })();
    </script>
</t:pageTemplate>
