package org.example.mypracticepal.common;

import jakarta.servlet.Filter;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.ServletRequest;
import jakarta.servlet.ServletResponse;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.util.Set;

@WebFilter("/*")
public class AccessControlFilter implements Filter {

    private static final Set<String> ADMIN_ONLY = Set.of(
            "/AdminDashboard",
            "/AddCompany",
            "/DeleteDomain",
            "/DeleteUser",
            "/ModerateCompanyApproval",
            "/ModerateJobApproval",
            "/SetApplicationDeadline",
            "/ImportStudents",
            "/ImportGrades",
            "/ExportGrades",
            "/CreateTutoringJob",
            "/AssignTutoring"
    );

    private static final Set<String> COMPANY_ONLY = Set.of(
            "/CompanyDashboard",
            "/CreateJob",
            "/EditJob",
            "/ViewApplicants",
            "/UpdateApplicationStatus"
    );

    private static final Set<String> STUDENT_ONLY = Set.of(
            "/StudentDashboard",
            "/StudentProfile",
            "/StudentProfileView",
            "/ApplyJob"
    );

    private static final Set<String> ADMIN_OR_COMPANY = Set.of(
            "/ApplicantProfile"
    );

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {

        HttpServletRequest httpRequest = (HttpServletRequest) request;
        HttpServletResponse httpResponse = (HttpServletResponse) response;
        String contextPath = httpRequest.getContextPath();
        String path = extractPath(httpRequest);
        UserDto user = currentUser(httpRequest);

        if (isDirectJspAccess(path)) {
            redirectToLoginOrDashboard(httpResponse, contextPath, user);
            return;
        }

        if (isPublic(path)) {
            if (user != null && ("/Login".equals(path) || "/Register".equals(path))) {
                httpResponse.sendRedirect(contextPath + dashboardForRole(user.getRole()));
                return;
            }
            chain.doFilter(request, response);
            return;
        }

        if (user == null) {
            httpResponse.sendRedirect(contextPath + "/Login");
            return;
        }

        if (!isAuthorized(path, user.getRole())) {
            httpResponse.sendRedirect(contextPath + dashboardForRole(user.getRole()));
            return;
        }

        chain.doFilter(request, response);
    }

    private UserDto currentUser(HttpServletRequest request) {
        HttpSession session = request.getSession(false);
        return session == null ? null : (UserDto) session.getAttribute("user");
    }

    private boolean isPublic(String path) {
        return "/Login".equals(path)
                || "/Register".equals(path)
                || "/Logout".equals(path)
                || "/pages/login.jsp".equals(path)
                || "/pages/signup.jsp".equals(path)
                || path.startsWith("/assets/")
                || path.startsWith("/webjars/");
    }

    private boolean isAuthorized(String path, String role) {
        if (ADMIN_ONLY.contains(path)) {
            return "ADMIN".equals(role);
        }
        if (COMPANY_ONLY.contains(path)) {
            return "COMPANY".equals(role);
        }
        if (STUDENT_ONLY.contains(path)) {
            return "STUDENT".equals(role);
        }
        if (ADMIN_OR_COMPANY.contains(path)) {
            return "ADMIN".equals(role) || "COMPANY".equals(role);
        }
        return true;
    }

    private boolean isDirectJspAccess(String path) {
        return path.startsWith("/pages/")
                && !"/pages/login.jsp".equals(path)
                && !"/pages/signup.jsp".equals(path);
    }

    private void redirectToLoginOrDashboard(HttpServletResponse response, String contextPath, UserDto user)
            throws IOException {
        if (user == null) {
            response.sendRedirect(contextPath + "/Login");
            return;
        }
        response.sendRedirect(contextPath + dashboardForRole(user.getRole()));
    }

    private String dashboardForRole(String role) {
        if ("ADMIN".equals(role)) {
            return "/AdminDashboard";
        }
        if ("COMPANY".equals(role)) {
            return "/CompanyDashboard";
        }
        return "/StudentDashboard";
    }

    private String extractPath(HttpServletRequest request) {
        String contextPath = request.getContextPath();
        return request.getRequestURI().substring(contextPath.length());
    }
}
