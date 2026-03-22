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
import org.example.mypracticepal.entities.JobPosting;
import org.example.mypracticepal.entities.User;

import java.io.IOException;
import java.util.List;

@WebServlet(name = "CompanyDashboard", value = "/CompanyDashboard")
public class CompanyDashboard extends HttpServlet {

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

        User company = userBean.findByEmail(user.getEmail());
        List<JobPosting> postings = company != null ? jobPostingBean.findByCompany(company.getId()) : List.of();

        request.setAttribute("company", company);
        request.setAttribute("jobPostings", postings);
        request.getRequestDispatcher("/pages/company_dashboard.jsp").forward(request, response);
    }
}
