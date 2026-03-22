package org.example.mypracticepal.servlets;

import jakarta.inject.Inject;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.example.mypracticepal.common.UserDto;
import org.example.mypracticepal.ejb.ChatBean;
import org.example.mypracticepal.ejb.UserBean;
import org.example.mypracticepal.entities.ChatMessage;
import org.example.mypracticepal.entities.User;

import java.io.IOException;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;

@WebServlet(name = "ChatServlet", value = "/Chat")
public class ChatServlet extends HttpServlet {

    @Inject
    private ChatBean chatBean;

    @Inject
    private UserBean userBean;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        UserDto currentUser = (UserDto) request.getSession().getAttribute("user");
        String withIdStr = request.getParameter("with");
        String format = request.getParameter("format");

        if (currentUser == null || currentUser.getId() == null) {
            response.sendRedirect(request.getContextPath() + "/Login");
            return;
        }

        Long withId = null;
        if (withIdStr != null && !withIdStr.isEmpty()) {
            try {
                withId = Long.parseLong(withIdStr);
            } catch (NumberFormatException ignored) {
                withId = null;
            }
        }

        if ("json".equalsIgnoreCase(format)) {
            if (withId == null) {
                response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                response.setContentType("application/json");
                response.getWriter().write("{\"error\":\"missing 'with' parameter\"}");
                return;
            }

            List<ChatMessage> history = chatBean.getChatHistory(currentUser.getId(), withId);
            writeHistoryJson(response, history);
            return;
        }

        List<User> partners = chatBean.getConversationPartners(currentUser.getId());
        User selectedUser = null;

        if (withId != null) {
            selectedUser = userBean.findById(withId);
            if (selectedUser != null) {
                final Long targetId = withId;
                boolean alreadyPresent = partners.stream().anyMatch(u -> u.getId().equals(targetId));
                if (!alreadyPresent) {
                    partners = new ArrayList<>(partners);
                    partners.add(0, selectedUser);
                }
            }
        } else if (!partners.isEmpty()) {
            selectedUser = partners.get(0);
            withId = selectedUser.getId();
        }

        List<ChatMessage> history = withId != null
                ? chatBean.getChatHistory(currentUser.getId(), withId)
                : Collections.emptyList();

        request.setAttribute("history", history);
        request.setAttribute("receiverId", withId);
        request.setAttribute("partners", partners);
        request.setAttribute("selectedUserName", selectedUser != null ? selectedUser.getFullName() : null);
        request.setAttribute("selectedUserRole", selectedUser != null && selectedUser.getRole() != null ? selectedUser.getRole().toString() : null);

        request.getRequestDispatcher("/pages/chat.jsp").forward(request, response);
    }

    private void writeHistoryJson(HttpServletResponse response, List<ChatMessage> history) throws IOException {
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");

        StringBuilder sb = new StringBuilder();
        sb.append("[");
        for (int i = 0; i < history.size(); i++) {
            ChatMessage msg = history.get(i);
            sb.append("{")
                    .append("\"id\":").append(msg.getId()).append(",")
                    .append("\"senderId\":").append(msg.getSender().getId()).append(",")
                    .append("\"receiverId\":").append(msg.getReceiver().getId()).append(",")
                    .append("\"content\":\"").append(escapeJson(msg.getContent())).append("\",")
                    .append("\"sentAt\":\"").append(msg.getSentAt()).append("\"")
                    .append("}");
            if (i < history.size() - 1) {
                sb.append(",");
            }
        }
        sb.append("]");
        response.getWriter().write(sb.toString());
    }

    private String escapeJson(String value) {
        if (value == null) {
            return "";
        }
        return value
                .replace("\\", "\\\\")
                .replace("\"", "\\\"")
                .replace("\r", "\\r")
                .replace("\n", "\\n");
    }
}
