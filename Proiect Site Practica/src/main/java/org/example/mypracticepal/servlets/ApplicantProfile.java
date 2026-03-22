package org.example.mypracticepal.servlets;

import jakarta.inject.Inject;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.example.mypracticepal.common.UserDto;
import org.example.mypracticepal.ejb.UserBean;
import org.example.mypracticepal.entities.StudentProfile;
import org.example.mypracticepal.entities.User;

import java.io.IOException;

@WebServlet(name = "ApplicantProfile", value = "/ApplicantProfile")
public class ApplicantProfile extends HttpServlet {

    @Inject
    private UserBean userBean;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        UserDto sessionUser = (UserDto) request.getSession().getAttribute("user");
        if (sessionUser == null || (!"COMPANY".equals(sessionUser.getRole()) && !"ADMIN".equals(sessionUser.getRole()))) {
            response.sendRedirect(request.getContextPath() + "/Login");
            return;
        }

        Long userId = parseId(request.getParameter("userId"));
        if (userId == null) {
            response.sendRedirect(request.getContextPath() + "/CompanyDashboard");
            return;
        }

        User student = userBean.findById(userId);
        StudentProfile profile = userBean.getProfileById(userId);

        if (student == null) {
            response.sendRedirect(request.getContextPath() + "/CompanyDashboard");
            return;
        }

        request.setAttribute("student", student);
        request.setAttribute("profile", profile);
        request.getRequestDispatcher("/pages/student_profile_view.jsp").forward(request, response);
    }

    private Long parseId(String raw) {
        try {
            return Long.parseLong(raw);
        } catch (Exception e) {
            return null;
        }
    }
}
