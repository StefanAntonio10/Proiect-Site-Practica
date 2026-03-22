package org.example.mypracticepal.servlets;

import jakarta.inject.Inject;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.example.mypracticepal.common.SessionUtil;
import org.example.mypracticepal.common.UserDto;
import org.example.mypracticepal.common.UserRole;
import org.example.mypracticepal.ejb.UserBean;
import org.example.mypracticepal.entities.User;

import java.io.IOException;

@WebServlet(name = "Register", value = "/Register")
public class Register extends HttpServlet {

    @Inject
    private UserBean userBean;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        request.getRequestDispatcher("/pages/signup.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        try {
            String email = normalizeEmailParam(request.getParameter("email"));
            if (!isEmailLike(email)) {
                response.sendRedirect(request.getContextPath() + "/Register?error=invalid_email");
                return;
            }
            String password = request.getParameter("password");
            String confirmPassword = request.getParameter("confirmPassword");
            if (password == null || !password.equals(confirmPassword)) {
                response.sendRedirect(request.getContextPath() + "/Register?error=password_mismatch");
                return;
            }

            UserDto userDto = new UserDto(
                    null,
                    request.getParameter("name"),
                    email,
                    password,
                    null
            );

            User createdUser = userBean.createUser(userDto);

            if (createdUser.getRole() == UserRole.COMPANY
                    && createdUser.getApprovalStatus() == User.ApprovalStatus.PENDING) {
                response.sendRedirect(request.getContextPath() + "/Login?success=company_registered_pending");
                return;
            }

            UserDto userSessionDto = new UserDto(
                    createdUser.getId(),
                    createdUser.getFullName(),
                    createdUser.getEmail(),
                    null,
                    createdUser.getRole().toString()
            );
            SessionUtil.renewAuthenticatedSession(request, userSessionDto);

            if (createdUser.getRole() == UserRole.ADMIN) {
                response.sendRedirect(request.getContextPath() + "/AdminDashboard");
            } else if (createdUser.getRole() == UserRole.STUDENT) {
                response.sendRedirect(request.getContextPath() + "/StudentDashboard");
            } else {
                response.sendRedirect(request.getContextPath() + "/CompanyDashboard");
            }

        } catch (Exception e) {
            response.sendRedirect(request.getContextPath() + "/Register?error=unauthorized");
        }
    }

    private String normalizeEmailParam(String raw) {
        if (raw == null) {
            return null;
        }
        String trimmed = raw.trim();
        return trimmed.isEmpty() ? null : trimmed;
    }

    private boolean isEmailLike(String email) {
        if (email == null) {
            return false;
        }
        int at = email.indexOf('@');
        int dot = email.lastIndexOf('.');
        return at > 0 && dot > at + 1 && dot < email.length() - 1;
    }
}
