package org.example.mypracticepal.servlets;

import jakarta.enterprise.inject.spi.CDI;
import jakarta.servlet.http.HttpSession;
import jakarta.websocket.CloseReason;
import jakarta.websocket.EndpointConfig;
import jakarta.websocket.OnClose;
import jakarta.websocket.OnError;
import jakarta.websocket.OnMessage;
import jakarta.websocket.OnOpen;
import jakarta.websocket.Session;
import jakarta.websocket.server.PathParam;
import jakarta.websocket.server.ServerEndpoint;
import org.example.mypracticepal.common.ChatWebSocketSessionConfigurator;
import org.example.mypracticepal.common.UserDto;
import org.example.mypracticepal.ejb.ChatBean;
import org.example.mypracticepal.ejb.UserBean;
import org.example.mypracticepal.entities.ChatMessage;
import org.example.mypracticepal.entities.User;

import java.io.IOException;
import java.util.Set;
import java.util.concurrent.ConcurrentHashMap;
import java.util.logging.Level;
import java.util.logging.Logger;

@ServerEndpoint(
        value = "/chat/{userId}",
        configurator = ChatWebSocketSessionConfigurator.class
)
public class ChatEndpoint {

    private static final Logger LOGGER = Logger.getLogger(ChatEndpoint.class.getName());
    private static final String AUTHENTICATED_USER_ID = "authenticatedUserId";
    private static final int MAX_MESSAGE_LENGTH = 4000;
    private static final ConcurrentHashMap<Long, Set<Session>> SESSIONS = new ConcurrentHashMap<>();

    @OnOpen
    public void onOpen(Session session, EndpointConfig config, @PathParam("userId") Long userId) throws IOException {
        HttpSession httpSession = (HttpSession) config.getUserProperties()
                .get(ChatWebSocketSessionConfigurator.HTTP_SESSION_PROPERTY);
        UserDto authenticatedUser = httpSession == null ? null : (UserDto) httpSession.getAttribute("user");

        if (authenticatedUser == null
                || authenticatedUser.getId() == null
                || userId == null
                || !authenticatedUser.getId().equals(userId)) {
            session.close(new CloseReason(
                    CloseReason.CloseCodes.VIOLATED_POLICY,
                    "Authentication required"
            ));
            return;
        }

        session.getUserProperties().put(AUTHENTICATED_USER_ID, authenticatedUser.getId());
        SESSIONS.computeIfAbsent(authenticatedUser.getId(), ignored -> ConcurrentHashMap.newKeySet()).add(session);
    }

    @OnMessage
    public void onMessage(String payload, Session session) throws IOException {
        Long senderId = (Long) session.getUserProperties().get(AUTHENTICATED_USER_ID);
        if (senderId == null) {
            session.close(new CloseReason(
                    CloseReason.CloseCodes.VIOLATED_POLICY,
                    "Missing authenticated user"
            ));
            return;
        }

        ChatPayload message = ChatPayload.parse(payload);
        if (message == null || senderId.equals(message.receiverId())) {
            return;
        }

        UserBean userBean = CDI.current().select(UserBean.class).get();
        ChatBean chatBean = CDI.current().select(ChatBean.class).get();
        User sender = userBean.findById(senderId);
        User receiver = userBean.findById(message.receiverId());

        if (sender == null || receiver == null) {
            return;
        }

        ChatMessage chatMessage = new ChatMessage();
        chatMessage.setSender(sender);
        chatMessage.setReceiver(receiver);
        chatMessage.setContent(message.text());
        chatBean.saveMessage(chatMessage);

        String outboundMessage = senderId + ":" + message.text();
        broadcastToUser(message.receiverId(), outboundMessage, null);
        broadcastToUser(senderId, outboundMessage, session);
    }

    @OnClose
    public void onClose(Session session) {
        Long authenticatedUserId = (Long) session.getUserProperties().get(AUTHENTICATED_USER_ID);
        if (authenticatedUserId == null) {
            return;
        }

        Set<Session> userSessions = SESSIONS.get(authenticatedUserId);
        if (userSessions == null) {
            return;
        }

        userSessions.remove(session);
        if (userSessions.isEmpty()) {
            SESSIONS.remove(authenticatedUserId);
        }
    }

    @OnError
    public void onError(Session session, Throwable throwable) {
        LOGGER.log(Level.FINE, "WebSocket chat error", throwable);
    }

    private void broadcastToUser(Long userId, String payload, Session excludedSession) {
        Set<Session> userSessions = SESSIONS.get(userId);
        if (userSessions == null || userSessions.isEmpty()) {
            return;
        }

        for (Session userSession : userSessions) {
            if (userSession == null || !userSession.isOpen() || userSession.equals(excludedSession)) {
                continue;
            }
            try {
                userSession.getBasicRemote().sendText(payload);
            } catch (IOException exception) {
                LOGGER.log(Level.FINE, "Failed to deliver chat message", exception);
            }
        }
    }

    private record ChatPayload(Long receiverId, String text) {

        private static ChatPayload parse(String payload) {
            if (payload == null) {
                return null;
            }

            String[] parts = payload.split(":", 2);
            if (parts.length != 2) {
                return null;
            }

            try {
                Long receiverId = Long.parseLong(parts[0]);
                String text = normalizeText(parts[1]);
                if (receiverId == null || text == null) {
                    return null;
                }
                return new ChatPayload(receiverId, text);
            } catch (NumberFormatException exception) {
                return null;
            }
        }

        private static String normalizeText(String value) {
            if (value == null) {
                return null;
            }
            String trimmed = value.trim();
            if (trimmed.isEmpty()) {
                return null;
            }
            if (trimmed.length() > ChatEndpoint.MAX_MESSAGE_LENGTH) {
                return trimmed.substring(0, ChatEndpoint.MAX_MESSAGE_LENGTH);
            }
            return trimmed;
        }
    }
}
