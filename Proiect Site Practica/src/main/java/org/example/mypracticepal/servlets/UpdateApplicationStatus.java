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

@WebServlet(name = "UpdateApplicationStatus", value = "/UpdateApplicationStatus")
public class UpdateApplicationStatus extends HttpServlet {

    @Inject
    private ApplicationBean applicationBean;

    @Inject
    private UserBean userBean;

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        UserDto current = (UserDto) request.getSession().getAttribute("user");
        if (current == null || !"COMPANY".equals(current.getRole())) {
            response.sendRedirect(request.getContextPath() + "/Login");
            return;
        }

        Long appId = parseId(request.getParameter("applicationId"));
        String statusRaw = request.getParameter("status");
        Application.Status status = parseStatus(statusRaw);

        if (appId == null || status == null) {
            response.sendRedirect(request.getContextPath() + "/CompanyDashboard?error=invalid_status");
            return;
        }

        User company = userBean.findByEmail(current.getEmail());
        Application application = (company == null) ? null : applicationBean.findWithJob(appId)
                .filter(app -> app.getJob().getCompany().getId().equals(company.getId()))
                .orElse(null);

        if (application == null) {
            response.sendRedirect(request.getContextPath() + "/CompanyDashboard?error=forbidden");
            return;
        }

        String interviewSummary = request.getParameter("interviewSummary");
        String interviewResult = request.getParameter("interviewResult");
        String finalGrade = request.getParameter("finalGrade");

        if (status == Application.Status.ACCEPTED) {
            applicationBean.acceptAndResolveOthers(appId);
        }
        applicationBean.updateEvaluation(appId, status, interviewSummary, interviewResult, finalGrade);

        String referer = request.getHeader("Referer");
        response.sendRedirect(referer != null ? referer : request.getContextPath() + "/CompanyDashboard");
    }

    private Long parseId(String raw) {
        try {
            return Long.parseLong(raw);
        } catch (Exception e) {
            return null;
        }
    }

    private Application.Status parseStatus(String raw) {
        try {
            return Application.Status.valueOf(raw);
        } catch (Exception e) {
            return null;
        }
    }
}
