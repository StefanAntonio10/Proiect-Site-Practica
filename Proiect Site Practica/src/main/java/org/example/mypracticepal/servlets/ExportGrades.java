package org.example.mypracticepal.servlets;

import jakarta.inject.Inject;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.example.mypracticepal.common.UserDto;
import org.example.mypracticepal.ejb.ApplicationBean;
import org.example.mypracticepal.entities.Application;

import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.util.List;

@WebServlet(name = "ExportGrades", value = "/ExportGrades")
public class ExportGrades extends HttpServlet {

    @Inject
    private ApplicationBean applicationBean;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        UserDto admin = (UserDto) request.getSession().getAttribute("user");
        if (admin == null || !"ADMIN".equals(admin.getRole())) {
            response.sendRedirect(request.getContextPath() + "/Login");
            return;
        }

        List<Application> applications = applicationBean.listForGradeExport();

        response.setCharacterEncoding(StandardCharsets.UTF_8.name());
        response.setContentType("text/csv; charset=UTF-8");
        response.setHeader("Content-Disposition", "attachment; filename=internship-grades.csv");

        StringBuilder csv = new StringBuilder();
        csv.append("Student Name,Student Email,Company,Position,Status,Interview Result,Final Grade,Department Assigned\n");

        for (Application app : applications) {
            csv.append(csv(app.getStudent().getFullName())).append(',')
                    .append(csv(app.getStudent().getEmail())).append(',')
                    .append(csv(app.getJob().getCompany().getFullName())).append(',')
                    .append(csv(app.getJob().getTitle())).append(',')
                    .append(csv(app.getStatus().name())).append(',')
                    .append(csv(app.getInterviewResult())).append(',')
                    .append(csv(app.getFinalGrade())).append(',')
                    .append(csv(String.valueOf(app.isAssignedByDepartment())))
                    .append("\n");
        }

        response.getWriter().write(csv.toString());
    }

    private String csv(String value) {
        if (value == null) {
            return "\"\"";
        }
        return "\"" + value.replace("\"", "\"\"") + "\"";
    }
}
