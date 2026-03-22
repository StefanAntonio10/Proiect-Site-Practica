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
import org.example.mypracticepal.ejb.WhitelistBean;
import org.example.mypracticepal.entities.User;

import java.io.IOException;

@WebServlet(name = "Login", value = "/Login")
public class Login extends HttpServlet {

    @Inject
    private UserBean userBean;

    @Inject
    private WhitelistBean whitelistBean;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        request.getRequestDispatcher("/pages/login.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String email = normalizeEmailParam(request.getParameter("email"));
        if (!isEmailLike(email)) {
            response.sendRedirect(request.getContextPath() + "/Login?error=invalid_email");
            return;
        }
        String password = request.getParameter("password");

        User userEntity = userBean.verifyUser(email, password);
        if (userEntity == null) {
            response.sendRedirect(request.getContextPath() + "/Login?error=invalid_credentials");
            return;
        }

        if (!whitelistBean.isDomainAllowed(userEntity.getEmail())) {
            response.sendRedirect(request.getContextPath() + "/Login?error=access_denied");
            return;
        }

        if (userEntity.getRole() == UserRole.COMPANY) {
            if (userEntity.getApprovalStatus() == User.ApprovalStatus.PENDING) {
                response.sendRedirect(request.getContextPath() + "/Login?error=company_pending");
                return;
            }
            if (userEntity.getApprovalStatus() == User.ApprovalStatus.REJECTED) {
                response.sendRedirect(request.getContextPath() + "/Login?error=company_rejected");
                return;
            }
        }

        UserDto userSessionDto = new UserDto(
                userEntity.getId(),
                userEntity.getFullName(),
                userEntity.getEmail(),
                null,
                userEntity.getRole().toString()
        );

        SessionUtil.renewAuthenticatedSession(request, userSessionDto);

        if (userEntity.getRole() == UserRole.ADMIN) {
            response.sendRedirect(request.getContextPath() + "/AdminDashboard");
        } else if (userEntity.getRole() == UserRole.STUDENT) {
            response.sendRedirect(request.getContextPath() + "/StudentDashboard");
        } else {
            response.sendRedirect(request.getContextPath() + "/CompanyDashboard");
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
