package org.example.mypracticepal.servlets;

import jakarta.inject.Inject;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.example.mypracticepal.common.UserDto;
import org.example.mypracticepal.ejb.JobPostingBean;
import org.example.mypracticepal.ejb.UserBean;
import org.example.mypracticepal.entities.User;

import java.io.IOException;
import java.time.LocalDate;

@WebServlet(name = "CreateTutoringJob", value = "/CreateTutoringJob")
public class CreateTutoringJob extends HttpServlet {

    @Inject
    private JobPostingBean jobPostingBean;

    @Inject
    private UserBean userBean;

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        UserDto admin = (UserDto) request.getSession().getAttribute("user");
        if (admin == null || !"ADMIN".equals(admin.getRole())) {
            response.sendRedirect(request.getContextPath() + "/Login");
            return;
        }

        User adminUser = userBean.findByEmail(admin.getEmail());
        if (adminUser == null) {
            response.sendRedirect(request.getContextPath() + "/AdminDashboard?error=admin_not_found");
            return;
        }

        String title = trimToNull(request.getParameter("title"));
        String description = trimToNull(request.getParameter("description"));
        Integer targetStudyYear = parseStudyYear(request.getParameter("targetStudyYear"));
        Integer maxStudents = parsePositiveInt(request.getParameter("maxStudents"), 1);
        Integer internshipWeeks = parsePositiveInt(request.getParameter("internshipWeeks"), 8);

        LocalDate deadline = null;
        String deadlineRaw = request.getParameter("deadline");
        if (deadlineRaw != null && !deadlineRaw.isBlank()) {
            try {
                deadline = LocalDate.parse(deadlineRaw);
            } catch (Exception ignored) {
            }
        }
        if (deadline == null) {
            deadline = LocalDate.now().plusDays(30);
        }

        if (title == null) {
            response.sendRedirect(request.getContextPath() + "/AdminDashboard?error=missing_tutoring_title");
            return;
        }

        jobPostingBean.create(
                adminUser,
                title,
                description,
                "Faculty",
                "Tutoring",
                "Internship",
                "Onsite",
                null,
                null,
                null,
                deadline,
                maxStudents,
                targetStudyYear,
                true,
                internshipWeeks
        );

        response.sendRedirect(request.getContextPath() + "/AdminDashboard?success=tutoring_created");
    }

    private String trimToNull(String value) {
        if (value == null) {
            return null;
        }
        String trimmed = value.trim();
        return trimmed.isEmpty() ? null : trimmed;
    }

    private Integer parsePositiveInt(String raw, int fallback) {
        try {
            int value = Integer.parseInt(raw);
            return value < 1 ? fallback : value;
        } catch (Exception e) {
            return fallback;
        }
    }

    private Integer parseStudyYear(String raw) {
        try {
            int year = Integer.parseInt(raw);
            return (year < 1 || year > 6) ? null : year;
        } catch (Exception e) {
            return null;
        }
    }
}
