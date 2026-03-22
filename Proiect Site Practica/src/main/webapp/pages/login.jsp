<%@ page contentType="text/html; charset=UTF-8" %>
<%@ taglib prefix="t" tagdir="/WEB-INF/tags" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<t:pageTemplate pageTitle="Login - PracticePal">
    <div class="auth-layout">
        <section class="auth-showcase">
            <div>
                <p class="auth-kicker">Login simplificat</p>
                <h1 class="auth-title">Intri rapid si continui exact de unde ai ramas.</h1>
            </div>

            <p class="auth-copy">
                Interfata noua pune accent pe claritate: oportunitati usor de parcurs, statusuri vizibile,
                mesaje rapide si dashboard-uri care arata doar ce conteaza pentru rolul tau.
            </p>

            <ul class="auth-benefits">
                <li class="auth-benefit">
                    <span class="auth-benefit-icon"><i class="bi bi-lightning-charge"></i></span>
                    <div>Acces direct la listings, aplicatii, chat si setari imediat dupa autentificare.</div>
                </li>
                <li class="auth-benefit">
                    <span class="auth-benefit-icon"><i class="bi bi-layout-text-window"></i></span>
                    <div>Ierarhie vizuala mai clara pentru formulare, alerte si actiuni importante.</div>
                </li>
                <li class="auth-benefit">
                    <span class="auth-benefit-icon"><i class="bi bi-moon-stars"></i></span>
                    <div>Tema se poate schimba instant, fara sa iesi din fluxul de lucru.</div>
                </li>
            </ul>
        </section>

        <section class="auth-card">
            <div class="auth-card-header">
                <p class="eyebrow">Autentificare</p>
                <h2 class="auth-card-title">Bine ai revenit</h2>
                <p class="auth-card-subtitle">Foloseste contul existent pentru a deschide dashboard-ul personalizat.</p>
            </div>

            <c:if test="${param.error == 'invalid_email'}">
                <div class="alert alert-danger mb-0" role="alert">Formatul adresei de email este invalid.</div>
            </c:if>
            <c:if test="${param.error == 'invalid_credentials'}">
                <div class="alert alert-danger mb-0" role="alert">Emailul sau parola nu sunt corecte.</div>
            </c:if>
            <c:if test="${param.error == 'access_denied'}">
                <div class="alert alert-danger mb-0" role="alert">Domeniul nu mai este autorizat pentru autentificare.</div>
            </c:if>
            <c:if test="${param.error == 'company_pending'}">
                <div class="alert alert-warning mb-0" role="alert">Contul companiei este in asteptarea aprobarii administratorului.</div>
            </c:if>
            <c:if test="${param.error == 'company_rejected'}">
                <div class="alert alert-danger mb-0" role="alert">Contul companiei a fost respins. Contacteaza administratia pentru clarificari.</div>
            </c:if>
            <c:if test="${param.success == 'company_registered_pending'}">
                <div class="alert alert-info mb-0" role="alert">Contul a fost creat. Vei putea intra dupa aprobarea administratorului.</div>
            </c:if>

            <form action="${pageContext.request.contextPath}/Login" method="post" class="form-grid">
                <div>
                    <label class="form-label fw-semibold" for="email">Adresa de email</label>
                    <input type="email"
                           class="form-control"
                           id="email"
                           name="email"
                           placeholder="name@example.com"
                           autocomplete="username"
                           autofocus
                           required>
                    <div class="field-note">Introdu adresa folosita la inregistrare.</div>
                </div>

                <div>
                    <label class="form-label fw-semibold" for="password">Parola</label>
                    <div class="input-group">
                        <input type="password"
                               class="form-control"
                               id="password"
                               name="password"
                               placeholder="Parola"
                               autocomplete="current-password"
                               required>
                        <button class="btn btn-outline-secondary" type="button" data-password-toggle="#password" aria-label="Arata sau ascunde parola">
                            <i class="bi bi-eye"></i>
                        </button>
                    </div>
                    <div class="field-note">Poti afisa parola temporar din butonul din dreapta.</div>
                </div>

                <button class="btn btn-primary btn-lg w-100" type="submit">Conecteaza-te</button>
            </form>

            <ul class="helper-list">
                <li><i class="bi bi-check2-circle"></i><span>Studentii isi urmaresc aplicatiile si rezultatele in dashboard.</span></li>
                <li><i class="bi bi-check2-circle"></i><span>Companiile publica pozitii si comunica direct cu aplicantii.</span></li>
                <li><i class="bi bi-check2-circle"></i><span>Administratorii modereaza accesul si procesele globale.</span></li>
            </ul>

            <p class="mb-0 text-muted">
                Nu ai cont?
                <a href="${pageContext.request.contextPath}/Register" class="inline-link">Creeaza unul acum</a>
            </p>
        </section>
    </div>
</t:pageTemplate>
