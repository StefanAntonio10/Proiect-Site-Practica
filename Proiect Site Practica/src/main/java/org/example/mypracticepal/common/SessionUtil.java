package org.example.mypracticepal.common;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpSession;

public final class SessionUtil {

    private static final int SESSION_TIMEOUT_SECONDS = 30 * 60;

    private SessionUtil() {
    }

    public static HttpSession renewAuthenticatedSession(HttpServletRequest request, UserDto user) {
        HttpSession existingSession = request.getSession(false);
        if (existingSession != null) {
            existingSession.invalidate();
        }

        HttpSession newSession = request.getSession(true);
        newSession.setMaxInactiveInterval(SESSION_TIMEOUT_SECONDS);
        newSession.setAttribute("user", user);
        return newSession;
    }
}
