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
import java.util.Collections;
import java.util.List;

@WebServlet(name = "ViewApplicants", value = "/ViewApplicants")
public class ViewApplicants extends HttpServlet {

    @Inject
    private ApplicationBean applicationBean;

    @Inject
    private JobPostingBean jobPostingBean;

    @Inject
    private UserBean userBean;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        UserDto user = (UserDto) request.getSession().getAttribute("user");
        if (user == null || !"COMPANY".equals(user.getRole())) {
            response.sendRedirect(request.getContextPath() + "/Login");
            return;
        }

        Long jobId = parseId(request.getParameter("jobId"));
        if (jobId == null) {
            response.sendRedirect(request.getContextPath() + "/CompanyDashboard");
            return;
        }

        User company = userBean.findByEmail(user.getEmail());
        JobPosting job = jobPostingBean.findById(jobId);

        if (job == null || company == null || !job.getCompany().getId().equals(company.getId())) {
            response.sendRedirect(request.getContextPath() + "/CompanyDashboard");
            return;
        }

        List<Application> applications = applicationBean.listByJob(jobId);
        request.setAttribute("job", job);
        request.setAttribute("jobApplicants", applications != null ? applications : Collections.emptyList());
        request.setAttribute("applicationStatuses", Application.Status.values());
        request.setAttribute("acceptedCount", applicationBean.countAcceptedForJob(jobId));
        request.getRequestDispatcher("/pages/applicants.jsp").forward(request, response);
    }

    private Long parseId(String raw) {
        try {
            return Long.parseLong(raw);
        } catch (Exception e) {
            return null;
        }
    }
}
