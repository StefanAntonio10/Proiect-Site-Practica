package org.example.mypracticepal.common;

import jakarta.servlet.http.HttpSession;
import jakarta.websocket.HandshakeResponse;
import jakarta.websocket.server.HandshakeRequest;
import jakarta.websocket.server.ServerEndpointConfig;

public class ChatWebSocketSessionConfigurator extends ServerEndpointConfig.Configurator {

    public static final String HTTP_SESSION_PROPERTY = "httpSession";

    @Override
    public void modifyHandshake(ServerEndpointConfig config,
                                HandshakeRequest request,
                                HandshakeResponse response) {
        Object httpSession = request.getHttpSession();
        if (httpSession instanceof HttpSession session) {
            config.getUserProperties().put(HTTP_SESSION_PROPERTY, session);
        }
    }
}
