package org.example.mypracticepal.servlets;

import jakarta.inject.Inject;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.example.mypracticepal.common.UserDto;
import org.example.mypracticepal.ejb.ApplicationBean;
import org.example.mypracticepal.ejb.JobPostingBean;
import org.example.mypracticepal.ejb.UserBean;
import org.example.mypracticepal.entities.Application;
import org.example.mypracticepal.entities.JobPosting;
import org.example.mypracticepal.entities.User;

import java.io.IOException;

@WebServlet(name = "JobDetails", value = "/JobDetails")
public class JobDetails extends HttpServlet {

    @Inject
    private JobPostingBean jobPostingBean;

    @Inject
    private ApplicationBean applicationBean;

    @Inject
    private UserBean userBean;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        UserDto current = (UserDto) request.getSession().getAttribute("user");
        if (current == null) {
            response.sendRedirect(request.getContextPath() + "/Login");
            return;
        }

        Long jobId = parseId(request.getParameter("jobId"));
        if (jobId == null) {
            response.sendRedirect(request.getContextPath() + "/Listings");
            return;
        }

        JobPosting job = jobPostingBean.findById(jobId);
        if (job == null) {
            response.sendRedirect(request.getContextPath() + "/Listings");
            return;
        }

        boolean isAdmin = "ADMIN".equals(current.getRole());
        boolean isCompanyOwner = "COMPANY".equals(current.getRole())
                && job.getCompany() != null
                && current.getId() != null
                && current.getId().equals(job.getCompany().getId());

        boolean isVisibleForGeneralUsers = job.getApprovalStatus() == JobPosting.ApprovalStatus.APPROVED
                && (job.getStatus() == JobPosting.Status.OPEN || isAdmin || isCompanyOwner);

        if (!isVisibleForGeneralUsers && !isAdmin && !isCompanyOwner) {
            response.sendRedirect(request.getContextPath() + "/Listings");
            return;
        }

        request.setAttribute("job", job);
        long acceptedCount = applicationBean.countAcceptedForJob(jobId);
        request.setAttribute("acceptedCount", acceptedCount);
        request.setAttribute("remainingSeats", Math.max(0, (job.getMaxStudents() == null ? 1 : job.getMaxStudents()) - acceptedCount));

        if ("STUDENT".equals(current.getRole())) {
            User student = userBean.findByEmail(current.getEmail());
            if (student != null) {
                Application app = applicationBean.findByStudentAndJob(student.getId(), jobId).orElse(null);
                request.setAttribute("myApplication", app);
            }
        }

        request.getRequestDispatcher("/pages/job_details.jsp").forward(request, response);
    }

    private Long parseId(String raw) {
        try {
            return Long.parseLong(raw);
        } catch (Exception e) {
            return null;
        }
    }
}
