package org.example.mypracticepal.servlets;

import jakarta.inject.Inject;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.example.mypracticepal.common.UserDto;
import org.example.mypracticepal.common.UserRole;
import org.example.mypracticepal.ejb.JobPostingBean;
import org.example.mypracticepal.ejb.UserBean;
import org.example.mypracticepal.entities.JobPosting;
import org.example.mypracticepal.entities.User;

import java.io.IOException;
import java.util.List;

@WebServlet(name = "CompanyProfile", value = "/CompanyProfile")
public class CompanyProfile extends HttpServlet {

    @Inject
    private UserBean userBean;

    @Inject
    private JobPostingBean jobPostingBean;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        UserDto sessionUser = (UserDto) request.getSession().getAttribute("user");
        if (sessionUser == null) {
            response.sendRedirect(request.getContextPath() + "/Login");
            return;
        }

        boolean isAdminView = "ADMIN".equals(sessionUser.getRole());
        boolean isCompanyView = "COMPANY".equals(sessionUser.getRole());
        boolean isStudentView = "STUDENT".equals(sessionUser.getRole());
        if (!isAdminView && !isCompanyView && !isStudentView) {
            response.sendRedirect(request.getContextPath() + "/Login");
            return;
        }

        Long companyId = null;
        String backLink = "/Listings";
        if (isCompanyView) {
            backLink = "/CompanyDashboard";
            companyId = sessionUser.getId();
            if (companyId == null) {
                User fallback = userBean.findByEmail(sessionUser.getEmail());
                companyId = fallback != null ? fallback.getId() : null;
            }
            if (companyId == null) {
                response.sendRedirect(request.getContextPath() + backLink);
                return;
            }
        } else {
            if (isAdminView) {
                backLink = "/AdminDashboard";
            }
            companyId = parseId(request.getParameter("userId"));
            if (companyId == null) {
                response.sendRedirect(request.getContextPath() + backLink);
                return;
            }
        }

        User company = userBean.findById(companyId);
        if (company == null || company.getRole() != UserRole.COMPANY) {
            response.sendRedirect(request.getContextPath() + backLink);
            return;
        }

        List<JobPosting> allPostings = jobPostingBean.findByCompany(companyId);
        if (isStudentView) {
            allPostings = allPostings.stream()
                    .filter(posting -> posting.getApprovalStatus() == JobPosting.ApprovalStatus.APPROVED)
                    .toList();
        }
        List<JobPosting> openPostings = allPostings.stream()
                .filter(posting -> posting.getStatus() == null || posting.getStatus() == JobPosting.Status.OPEN)
                .toList();
        List<JobPosting> closedPostings = allPostings.stream()
                .filter(posting -> posting.getStatus() == JobPosting.Status.CLOSED)
                .toList();

        request.setAttribute("company", company);
        request.setAttribute("openPostings", openPostings);
        request.setAttribute("closedPostings", closedPostings);
        request.setAttribute("totalCount", allPostings.size());
        request.setAttribute("openCount", openPostings.size());
        request.setAttribute("closedCount", closedPostings.size());
        request.setAttribute("backLink", backLink);

        request.getRequestDispatcher("/pages/company_profile_view.jsp").forward(request, response);
    }

    private Long parseId(String raw) {
        try {
            return Long.parseLong(raw);
        } catch (Exception e) {
            return null;
        }
    }
}
