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
import org.example.mypracticepal.ejb.SystemSettingBean;
import org.example.mypracticepal.ejb.UserBean;
import org.example.mypracticepal.ejb.WhitelistBean;

import java.io.IOException;

@WebServlet(name = "AdminDashboard", value = "/AdminDashboard")
public class AdminDashboard extends HttpServlet {

    private static final int STUDENT_PAGE_SIZE = 10;

    @Inject
    private UserBean userBean;

    @Inject
    private WhitelistBean whitelistBean;

    @Inject
    private JobPostingBean jobPostingBean;

    @Inject
    private ApplicationBean applicationBean;

    @Inject
    private SystemSettingBean systemSettingBean;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        UserDto currentUser = (UserDto) request.getSession().getAttribute("user");
        if (currentUser == null || !"ADMIN".equals(currentUser.getRole())) {
            response.sendRedirect(request.getContextPath() + "/Login");
            return;
        }

        String studentQuery = normalize(request.getParameter("studentsQuery"));
        int studentsPage = parsePage(request.getParameter("studentsPage"));
        int offset = (studentsPage - 1) * STUDENT_PAGE_SIZE;

        long totalUnassigned = userBean.countStudentsWithoutAcceptedInternship(studentQuery);
        int studentsTotalPages = Math.max(1, (int) Math.ceil(totalUnassigned / (double) STUDENT_PAGE_SIZE));
        studentsPage = Math.min(studentsPage, studentsTotalPages);
        offset = (studentsPage - 1) * STUDENT_PAGE_SIZE;

        request.setAttribute("users", userBean.getAllUsers());
        request.setAttribute("domains", whitelistBean.getAllDomains());

        request.setAttribute("pendingCompanies", userBean.listPendingCompanies());
        request.setAttribute("pendingJobs", jobPostingBean.findPendingApproval());

        request.setAttribute("positionsByYear", jobPostingBean.countApprovedPositionsByStudyYear());
        request.setAttribute("applicationDeadline", systemSettingBean.getApplicationDeadline());

        request.setAttribute("tutoringJobs", jobPostingBean.findOpenTutoringPositions());
        request.setAttribute("unassignedStudents", userBean.listStudentsWithoutAcceptedInternship(studentQuery, offset, STUDENT_PAGE_SIZE));
        request.setAttribute("studentsQuery", studentQuery);
        request.setAttribute("studentsPage", studentsPage);
        request.setAttribute("studentsTotalPages", studentsTotalPages);
        request.setAttribute("studentsHasPrev", studentsPage > 1);
        request.setAttribute("studentsHasNext", studentsPage < studentsTotalPages);

        request.setAttribute("monitoringApplications", applicationBean.listForAdminMonitoring());

        request.getRequestDispatcher("/pages/admin_dashboard.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        doGet(request, response);
    }

    private int parsePage(String raw) {
        try {
            int page = Integer.parseInt(raw);
            return Math.max(1, page);
        } catch (Exception e) {
            return 1;
        }
    }

    private String normalize(String raw) {
        if (raw == null) {
            return null;
        }
        String trimmed = raw.trim();
        return trimmed.isEmpty() ? null : trimmed;
    }
}
