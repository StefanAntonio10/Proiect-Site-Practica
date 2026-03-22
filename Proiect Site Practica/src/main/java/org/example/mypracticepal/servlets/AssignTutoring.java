package org.example.mypracticepal.servlets;

import jakarta.inject.Inject;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.example.mypracticepal.common.UserRole;
import org.example.mypracticepal.common.UserDto;
import org.example.mypracticepal.ejb.ApplicationBean;
import org.example.mypracticepal.ejb.JobPostingBean;
import org.example.mypracticepal.ejb.UserBean;
import org.example.mypracticepal.entities.JobPosting;
import org.example.mypracticepal.entities.User;

import java.io.IOException;

@WebServlet(name = "AssignTutoring", value = "/AssignTutoring")
public class AssignTutoring extends HttpServlet {

    @Inject
    private ApplicationBean applicationBean;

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

        Long studentId = parseId(request.getParameter("studentId"));
        Long tutoringJobId = parseId(request.getParameter("tutoringJobId"));

        if (studentId == null || tutoringJobId == null) {
            response.sendRedirect(request.getContextPath() + "/AdminDashboard?error=invalid_tutoring_assignment");
            return;
        }

        User student = userBean.findById(studentId);
        JobPosting tutoringJob = jobPostingBean.findById(tutoringJobId);

        if (student == null || student.getRole() != UserRole.STUDENT || tutoringJob == null) {
            response.sendRedirect(request.getContextPath() + "/AdminDashboard?error=invalid_tutoring_assignment");
            return;
        }

        if (!tutoringJob.isInFacultyTutoring()
                || tutoringJob.getStatus() != JobPosting.Status.OPEN
                || tutoringJob.getApprovalStatus() != JobPosting.ApprovalStatus.APPROVED) {
            response.sendRedirect(request.getContextPath() + "/AdminDashboard?error=invalid_tutoring_job");
            return;
        }

        applicationBean.assignStudentToTutoring(tutoringJob, student);
        response.sendRedirect(request.getContextPath() + "/AdminDashboard?success=tutoring_assigned");
    }

    private Long parseId(String raw) {
        try {
            return Long.parseLong(raw);
        } catch (Exception e) {
            return null;
        }
    }
}
