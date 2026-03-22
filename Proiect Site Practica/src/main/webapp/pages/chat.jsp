<%@ page contentType="text/html; charset=UTF-8" %>
<%@ taglib prefix="t" tagdir="/WEB-INF/tags" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>

<t:pageTemplate pageTitle="Messaging Center">
    <style>
        :root {
            --chat-accent: var(--app-accent);
            --chat-accent-strong: var(--app-accent-strong);
            --chat-bg: var(--app-surface);
            --chat-card: var(--app-card);
            --chat-border: var(--app-border);
        }

        .content-area {
            align-items: stretch !important;
            justify-content: stretch !important;
            overflow: hidden;
        }

        .chat-page {
            height: 100%;
            min-height: 0;
            box-sizing: border-box;
            overflow: hidden;
        }

        .chat-shell,
        .chat-shell > [class*="col-"] {
            height: 100%;
            min-height: 0;
        }

        .messaging-card {
            background: var(--chat-card);
            border-radius: 22px;
            overflow: hidden;
            border: 1px solid var(--chat-border);
            box-shadow: 0 12px 30px rgba(15, 23, 42, 0.08);
            height: 100%;
            min-height: 0;
        }

        .messaging-card > .row,
        .messaging-card > .row > [class*="col-"] {
            height: 100%;
            min-height: 0;
        }

        .chat-panel {
            display: flex;
            flex-direction: column;
            min-height: 0;
        }

        .messaging-sidebar {
            background: var(--chat-card);
            height: 100%;
            display: flex;
            flex-direction: column;
            min-height: 0;
        }

        .conversation-list {
            overflow-y: auto;
            overflow-x: hidden;
            flex-grow: 1;
            min-height: 0;
            padding: 8px 12px 12px;
        }

        .conversation-item {
            border: none;
            border-radius: 14px;
            margin: 4px 0;
            padding: 12px;
            background: var(--chat-bg);
            box-shadow: inset 0 0 0 1px var(--chat-border);
            transition: all 0.2s ease;
            width: 100%;
            box-sizing: border-box;
        }

        .conversation-item:hover {
            box-shadow: inset 0 0 0 1px var(--bs-primary-border-subtle);
        }

        .conversation-item.active {
            background: var(--app-accent-soft);
            box-shadow: inset 0 0 0 1px var(--bs-primary-border-subtle);
        }

        .avatar-seed {
            width: 40px;
            height: 40px;
            border-radius: 12px;
            background: var(--chat-accent-strong);
            color: #fff;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            font-weight: 700;
        }

        .chat-window {
            background: var(--chat-bg);
            overflow-y: auto;
            overflow-x: hidden;
            padding: 18px;
            display: flex;
            flex-direction: column;
            gap: 10px;
            flex: 1;
            min-height: 0;
        }

        .message-row {
            display: flex;
        }

        .message-bubble {
            max-width: 72%;
            padding: 10px 12px;
            border-radius: 14px;
            box-shadow: 0 12px 24px rgba(0, 0, 0, 0.05);
        }

        .message-bubble.mine {
            background: var(--chat-accent-strong);
            color: #fff;
            border-bottom-right-radius: 4px;
        }

        .message-bubble.theirs {
            background: var(--chat-card);
            color: var(--app-ink);
            border-bottom-left-radius: 4px;
        }

        .message-text {
            white-space: pre-wrap;
            word-break: break-word;
            overflow-wrap: anywhere;
        }

        .message-meta {
            font-size: 0.78rem;
            margin-top: 6px;
            opacity: 0.7;
        }

        .chat-composer {
            background: var(--chat-card);
            border-top: 1px solid var(--chat-border);
            padding: 16px;
        }

        .empty-state {
            border: 1px dashed var(--chat-border);
            border-radius: 14px;
            background: var(--chat-card);
        }

        .unread-dot {
            font-size: 0.65rem;
        }
    </style>

    <div class="container-fluid py-4 chat-page">
        <div class="row justify-content-center chat-shell">
            <div class="col-12">
                <div class="messaging-card shadow-sm">
                    <div class="row g-0">
                        <div class="col-lg-4 col-md-5 border-end messaging-sidebar">
                            <div class="p-3 d-flex align-items-center justify-content-between">
                                <div>
                                    <div class="text-uppercase text-muted small">Inbox</div>
                                    <h5 class="mb-0 fw-semibold">Conversatii</h5>
                                </div>
                            </div>
                            <div id="conversation-list" class="conversation-list">
                                <c:if test="${empty partners}">
                                    <div class="px-3 text-muted small">Nu exista conversatii inca. Trimite primul mesaj dintr-un profil.</div>
                                </c:if>
                                <c:forEach var="p" items="${partners}">
                                    <button type="button"
                                            class="w-100 conversation-item d-flex align-items-center ${receiverId == p.id ? 'active' : ''}"
                                            data-partner-id="${p.id}"
                                            data-partner-name="${fn:escapeXml(p.fullName)}"
                                            data-partner-role="${p.role}">
                                        <div class="avatar-seed me-3">${fn:toUpperCase(fn:substring(p.fullName, 0, 1))}</div>
                                        <div class="flex-grow-1 text-start">
                                            <div class="d-flex align-items-center justify-content-between">
                                                <span class="fw-semibold"><c:out value="${p.fullName}" /></span>
                                                <span class="badge bg-danger rounded-pill unread-dot d-none">Nou</span>
                                            </div>
                                            <small class="text-muted">${p.role}</small>
                                        </div>
                                    </button>
                                </c:forEach>
                            </div>
                        </div>
                        <div class="col-lg-8 col-md-7 chat-panel">
                            <div class="p-3 border-bottom d-flex align-items-center justify-content-between bg-white">
                                <div>
                                    <div class="text-uppercase text-muted small mb-1">Conversatie</div>
                                    <h5 class="mb-0 fw-semibold" id="chat-title">
                                        <c:choose>
                                            <c:when test="${not empty selectedUserName}">
                                                <c:out value="${selectedUserName}" />
                                            </c:when>
                                            <c:otherwise>
                                                Alege un partener din stanga
                                            </c:otherwise>
                                        </c:choose>
                                    </h5>
                                    <small class="text-primary" id="chat-role">
                                        <c:if test="${not empty selectedUserRole}">
                                            <c:out value="${selectedUserRole}" />
                                        </c:if>
                                    </small>
                                </div>
                            </div>

                            <div id="chat-window" class="chat-window">
                                <c:choose>
                                    <c:when test="${not empty receiverId}">
                                        <c:forEach var="msg" items="${history}">
                                            <div class="message-row ${msg.sender.id == sessionScope.user.id ? 'justify-content-end' : 'justify-content-start'}">
                                                <div class="message-bubble ${msg.sender.id == sessionScope.user.id ? 'mine' : 'theirs'}">
                                                    <div class="message-text"><c:out value="${msg.content}" /></div>
                                                    <div class="message-meta"><c:out value="${msg.sentAt}" /></div>
                                                </div>
                                            </div>
                                        </c:forEach>
                                    </c:when>
                                    <c:otherwise>
                                        <div class="empty-state text-center text-muted p-4">
                                            <h6 class="fw-semibold">Nici o conversatie selectata</h6>
                                            <p class="mb-0 small">Alege un partener din lista pentru a vedea istoricul si a trimite mesaje.</p>
                                        </div>
                                    </c:otherwise>
                                </c:choose>
                            </div>

                            <div class="chat-composer">
                                <div class="input-group">
                                    <input type="text"
                                           id="msg-input"
                                           class="form-control border-0 bg-light"
                                           placeholder="Scrie un mesaj..."
                                           autocomplete="off"
                                           <c:if test="${empty receiverId}">disabled</c:if>>
                                    <button class="btn btn-primary px-4" type="button" id="send-btn"
                                            onclick="handleMessageSend()"
                                            <c:if test="${empty receiverId}">disabled</c:if>>
                                        Trimite
                                    </button>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <script>
        const myId = "${sessionScope.user.id}";
        const contextPath = "${pageContext.request.contextPath}";
        let activePartnerId = "${receiverId}";
        let activePartnerName = "";
        const chatWindow = document.getElementById("chat-window");
        const msgInput = document.getElementById("msg-input");
        const sendBtn = document.getElementById("send-btn");

        function formatTime(sentAt) {
            if (!sentAt) {
                return new Date().toLocaleTimeString([], {hour: "2-digit", minute: "2-digit"});
            }
            const parsed = new Date(sentAt);
            if (isNaN(parsed.getTime())) {
                return sentAt;
            }
            return parsed.toLocaleTimeString([], {hour: "2-digit", minute: "2-digit"});
        }

        function appendMessage(senderId, content, sentAt) {
            const row = document.createElement("div");
            const isMine = String(senderId) === String(myId);
            row.className = "message-row " + (isMine ? "justify-content-end" : "justify-content-start");

            const bubble = document.createElement("div");
            bubble.className = "message-bubble " + (isMine ? "mine" : "theirs");

            const text = document.createElement("div");
            text.className = "message-text";
            text.textContent = content;

            const meta = document.createElement("div");
            meta.className = "message-meta";
            meta.textContent = formatTime(sentAt);

            bubble.appendChild(text);
            bubble.appendChild(meta);
            row.appendChild(bubble);
            chatWindow.appendChild(row);
            chatWindow.scrollTop = chatWindow.scrollHeight;
        }

        function renderHistory(messages) {
            chatWindow.innerHTML = "";
            if (!messages || messages.length === 0) {
                chatWindow.innerHTML = "<div class='empty-state text-center text-muted p-4'>Niciun mesaj inca. Incepe conversatia!</div>";
                return;
            }
            messages.forEach(msg => appendMessage(msg.senderId, msg.content, msg.sentAt));
        }

        async function loadConversation(partnerId, partnerName, partnerRole) {
            if (!partnerId) {
                return;
            }

            activePartnerId = partnerId;
            activePartnerName = partnerName || ("Utilizator #" + partnerId);

            document.getElementById("chat-title").textContent = activePartnerName;
            document.getElementById("chat-role").textContent = partnerRole || "";

            if (msgInput) {
                msgInput.disabled = false;
                msgInput.placeholder = "Scrie catre " + activePartnerName + "...";
            }
            if (sendBtn) {
                sendBtn.disabled = false;
            }

            document.querySelectorAll(".conversation-item").forEach(btn => btn.classList.remove("active"));
            const activeBtn = document.querySelector(".conversation-item[data-partner-id='" + partnerId + "']");
            if (activeBtn) {
                activeBtn.classList.add("active");
                clearUnread(partnerId);
            }

            chatWindow.innerHTML = "<div class='p-3 text-muted small'>Se incarca istoricul...</div>";
            try {
                const resp = await fetch(contextPath + "/Chat?with=" + partnerId + "&format=json", {
                    headers: {"Accept": "application/json"}
                });
                if (!resp.ok) {
                    throw new Error("Eroare la incarcarea istoricului");
                }
                const data = await resp.json();
                renderHistory(data);
            } catch (err) {
                chatWindow.innerHTML = "<div class='p-3 text-danger small'>" + err.message + "</div>";
            }
        }

        function handleMessageSend() {
            const content = msgInput ? msgInput.value.trim() : "";
            if (!content || !activePartnerId) {
                return;
            }
            if (typeof window.sendChatMessage !== "function") {
                alert("Conexiunea nu este activa. Reincarca pagina.");
                return;
            }
            window.sendChatMessage(activePartnerId, content);
            appendMessage(myId, content, new Date().toISOString());
            msgInput.value = "";
            msgInput.focus();
        }

        function clearUnread(partnerId) {
            const badge = document.querySelector(".conversation-item[data-partner-id='" + partnerId + "'] .unread-dot");
            if (badge) {
                badge.classList.add("d-none");
            }
        }

        function markUnread(partnerId) {
            const badge = document.querySelector(".conversation-item[data-partner-id='" + partnerId + "'] .unread-dot");
            if (badge) {
                badge.classList.remove("d-none");
            }
        }

        window.handleIncomingChatMessage = function(fromUserId, messageContent) {
            if (!fromUserId) {
                return false;
            }
            if (String(fromUserId) === String(activePartnerId)) {
                appendMessage(fromUserId, messageContent, new Date().toISOString());
                return true;
            }
            markUnread(fromUserId);
            return true;
        };

        document.querySelectorAll(".conversation-item").forEach(btn => {
            btn.addEventListener("click", () => {
                loadConversation(btn.dataset.partnerId, btn.dataset.partnerName, btn.dataset.partnerRole);
            });
        });

        if (activePartnerId) {
            const initialBtn = document.querySelector(".conversation-item[data-partner-id='" + activePartnerId + "']");
            if (initialBtn) {
                activePartnerName = initialBtn.dataset.partnerName || ("Utilizator #" + activePartnerId);
                document.getElementById("chat-title").textContent = activePartnerName;
                document.getElementById("chat-role").textContent = initialBtn.dataset.partnerRole || "";
                clearUnread(activePartnerId);
            }
            // Fetch latest history on load to get fresh data
            loadConversation(activePartnerId, activePartnerName, document.getElementById("chat-role").textContent);
        }

        if (msgInput) {
            msgInput.addEventListener("keydown", function (e) {
                if (e.key === "Enter") {
                    e.preventDefault();
                    handleMessageSend();
                }
            });
        }
    </script>
</t:pageTemplate>
