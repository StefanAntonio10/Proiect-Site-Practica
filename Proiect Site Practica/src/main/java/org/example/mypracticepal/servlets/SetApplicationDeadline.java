package org.example.mypracticepal.servlets;

import jakarta.inject.Inject;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.example.mypracticepal.common.UserDto;
import org.example.mypracticepal.ejb.SystemSettingBean;

import java.io.IOException;
import java.time.LocalDate;

@WebServlet(name = "SetApplicationDeadline", value = "/SetApplicationDeadline")
public class SetApplicationDeadline extends HttpServlet {

    @Inject
    private SystemSettingBean systemSettingBean;

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        UserDto admin = (UserDto) request.getSession().getAttribute("user");
        if (admin == null || !"ADMIN".equals(admin.getRole())) {
            response.sendRedirect(request.getContextPath() + "/Login");
            return;
        }

        String deadlineRaw = request.getParameter("applicationDeadline");
        LocalDate deadline = null;
        if (deadlineRaw != null && !deadlineRaw.isBlank()) {
            try {
                deadline = LocalDate.parse(deadlineRaw);
            } catch (Exception ignored) {
            }
        }

        systemSettingBean.setApplicationDeadline(deadline);
        response.sendRedirect(request.getContextPath() + "/AdminDashboard");
    }
}
