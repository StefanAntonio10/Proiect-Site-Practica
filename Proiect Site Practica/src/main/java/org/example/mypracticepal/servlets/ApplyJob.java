package org.example.mypracticepal.servlets;

import jakarta.inject.Inject;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.example.mypracticepal.common.ApplicationPolicy;
import org.example.mypracticepal.common.UserDto;
import org.example.mypracticepal.ejb.ApplicationBean;
import org.example.mypracticepal.ejb.JobPostingBean;
import org.example.mypracticepal.ejb.SystemSettingBean;
import org.example.mypracticepal.ejb.UserBean;
import org.example.mypracticepal.entities.JobPosting;
import org.example.mypracticepal.entities.User;

import java.io.IOException;
import java.time.LocalDate;

@WebServlet(name = "ApplyJob", value = "/ApplyJob")
public class ApplyJob extends HttpServlet {

    @Inject
    private ApplicationBean applicationBean;

    @Inject
    private JobPostingBean jobPostingBean;

    @Inject
    private UserBean userBean;

    @Inject
    private SystemSettingBean systemSettingBean;

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        UserDto user = (UserDto) request.getSession().getAttribute("user");
        if (user == null || !"STUDENT".equals(user.getRole())) {
            response.sendRedirect(request.getContextPath() + "/Login");
            return;
        }

        Long jobId = parseId(request.getParameter("jobId"));
        String coverLetter = request.getParameter("coverLetter");

        if (jobId == null) {
            response.sendRedirect(request.getContextPath() + "/Listings?error=missing_job");
            return;
        }

        JobPosting job = jobPostingBean.findById(jobId);
        User student = userBean.findByEmail(user.getEmail());
        if (job == null || student == null || job.getStatus() != JobPosting.Status.OPEN) {
            response.sendRedirect(request.getContextPath() + "/Listings?error=invalid_job");
            return;
        }

        if (job.isInFacultyTutoring()) {
            response.sendRedirect(request.getContextPath() + "/Listings?error=tutoring_admin_only");
            return;
        }

        if (job.getApprovalStatus() != JobPosting.ApprovalStatus.APPROVED
                || job.getCompany() == null
                || job.getCompany().getApprovalStatus() != User.ApprovalStatus.APPROVED) {
            response.sendRedirect(request.getContextPath() + "/Listings?error=not_approved");
            return;
        }

        if (applicationBean.findByStudentAndJob(student.getId(), job.getId()).isPresent()) {
            response.sendRedirect(request.getContextPath() + "/Listings?success=already_applied");
            return;
        }

        LocalDate today = LocalDate.now();
        LocalDate globalDeadline = systemSettingBean.getApplicationDeadline();

        boolean alreadyAssigned = applicationBean.studentHasAcceptedApplication(student.getId());
        long acceptedCount = applicationBean.countAcceptedForJob(job.getId());

        boolean canApply = ApplicationPolicy.canApply(
                today,
                job.getDeadline(),
                globalDeadline,
                alreadyAssigned,
                acceptedCount,
                job.getMaxStudents()
        );

        if (!canApply) {
            if (alreadyAssigned) {
                response.sendRedirect(request.getContextPath() + "/Listings?error=already_assigned");
                return;
            }
            if (ApplicationPolicy.isDeadlineExpired(today, job.getDeadline())) {
                response.sendRedirect(request.getContextPath() + "/Listings?error=deadline_passed");
                return;
            }
            if (ApplicationPolicy.isDeadlineExpired(today, globalDeadline)) {
                response.sendRedirect(request.getContextPath() + "/Listings?error=global_deadline_passed");
                return;
            }
            response.sendRedirect(request.getContextPath() + "/Listings?error=position_full");
            return;
        }

        applicationBean.apply(job, student, coverLetter);
        response.sendRedirect(request.getContextPath() + "/Listings?success=applied");
    }

    private Long parseId(String raw) {
        try {
            return Long.parseLong(raw);
        } catch (Exception e) {
            return null;
        }
    }
}
