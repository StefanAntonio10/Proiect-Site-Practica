package org.example.mypracticepal.servlets;

import jakarta.inject.Inject;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.example.mypracticepal.common.UserDto;
import org.example.mypracticepal.ejb.UserBean;
import org.example.mypracticepal.entities.User;

import java.io.IOException;

@WebServlet(name = "ModerateCompanyApproval", value = "/ModerateCompanyApproval")
public class ModerateCompanyApproval extends HttpServlet {

    @Inject
    private UserBean userBean;

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        UserDto admin = (UserDto) request.getSession().getAttribute("user");
        if (admin == null || !"ADMIN".equals(admin.getRole())) {
            response.sendRedirect(request.getContextPath() + "/Login");
            return;
        }

        Long userId = parseId(request.getParameter("userId"));
        User.ApprovalStatus status = parseStatus(request.getParameter("status"));

        if (userId != null && status != null) {
            userBean.moderateCompanyApproval(userId, status);
        }

        response.sendRedirect(request.getContextPath() + "/AdminDashboard");
    }

    private Long parseId(String raw) {
        try {
            return Long.parseLong(raw);
        } catch (Exception e) {
            return null;
        }
    }

    private User.ApprovalStatus parseStatus(String raw) {
        try {
            return User.ApprovalStatus.valueOf(raw);
        } catch (Exception e) {
            return null;
        }
    }
}
