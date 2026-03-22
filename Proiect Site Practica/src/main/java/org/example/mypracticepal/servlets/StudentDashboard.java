package org.example.mypracticepal.servlets;

import jakarta.inject.Inject;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.example.mypracticepal.common.UserDto;
import org.example.mypracticepal.ejb.ApplicationBean;
import org.example.mypracticepal.ejb.UserBean;
import org.example.mypracticepal.entities.Application;
import org.example.mypracticepal.entities.User;

import java.io.IOException;
import java.util.Collections;
import java.util.List;

@WebServlet(name = "StudentDashboard", value = "/StudentDashboard")
public class StudentDashboard extends HttpServlet {

    @Inject
    private UserBean userBean;

    @Inject
    private ApplicationBean applicationBean;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        UserDto user = (UserDto) request.getSession().getAttribute("user");

        if (user == null || !"STUDENT".equals(user.getRole())) {
            response.sendRedirect(request.getContextPath() + "/Login");
            return;
        }

        User student = userBean.findByEmail(user.getEmail());
        List<Application> applications = student == null
                ? Collections.emptyList()
                : applicationBean.listByStudent(student.getId());

        request.setAttribute("applications", applications);
        request.getRequestDispatcher("/pages/student_dashboard.jsp").forward(request, response);
    }
}
