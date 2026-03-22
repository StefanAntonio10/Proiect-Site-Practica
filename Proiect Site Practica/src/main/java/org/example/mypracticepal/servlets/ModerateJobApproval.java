package org.example.mypracticepal.servlets;

import jakarta.inject.Inject;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.example.mypracticepal.common.UserDto;
import org.example.mypracticepal.ejb.JobPostingBean;
import org.example.mypracticepal.entities.JobPosting;

import java.io.IOException;

@WebServlet(name = "ModerateJobApproval", value = "/ModerateJobApproval")
public class ModerateJobApproval extends HttpServlet {

    @Inject
    private JobPostingBean jobPostingBean;

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        UserDto admin = (UserDto) request.getSession().getAttribute("user");
        if (admin == null || !"ADMIN".equals(admin.getRole())) {
            response.sendRedirect(request.getContextPath() + "/Login");
            return;
        }

        Long jobId = parseId(request.getParameter("jobId"));
        JobPosting.ApprovalStatus status = parseStatus(request.getParameter("status"));

        if (jobId != null && status != null) {
            jobPostingBean.moderateApproval(jobId, status);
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

    private JobPosting.ApprovalStatus parseStatus(String raw) {
        try {
            return JobPosting.ApprovalStatus.valueOf(raw);
        } catch (Exception e) {
            return null;
        }
    }
}
