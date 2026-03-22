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

import java.io.IOException;

@WebServlet(name = "StudentProfileViewServlet", value = "/StudentProfileView")
public class StudentProfileViewServlet extends HttpServlet {

    @Inject
    UserBean userBean;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        UserDto sessionUser = (UserDto) request.getSession().getAttribute("user");

        if (sessionUser == null || !"STUDENT".equals(sessionUser.getRole())) {
            response.sendRedirect(request.getContextPath() + "/Login");
            return;
        }

        StudentProfile profile = userBean.getStudentProfileByEmail(sessionUser.getEmail());
        request.setAttribute("student", sessionUser);
        request.setAttribute("profile", profile);
        request.getRequestDispatcher("/pages/student_profile_view.jsp").forward(request, response);
    }
}
