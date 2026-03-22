package org.example.mypracticepal.filters;

import jakarta.servlet.Filter;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.ServletRequest;
import jakarta.servlet.ServletResponse;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import org.example.mypracticepal.common.UserDto;

import java.io.IOException;

@WebFilter("/*")
public class AuthFilter implements Filter {

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {

        HttpServletRequest httpRequest = (HttpServletRequest) request;
        HttpServletResponse httpResponse = (HttpServletResponse) response;

        String contextPath = httpRequest.getContextPath();
        String path = httpRequest.getRequestURI().substring(contextPath.length());

        HttpSession session = httpRequest.getSession(false);
        UserDto user = session == null ? null : (UserDto) session.getAttribute("user");

        if ("/".equals(path) || path.isBlank()) {
            if (user == null) {
                httpResponse.sendRedirect(contextPath + "/Login");
            } else {
                httpResponse.sendRedirect(contextPath + dashboardForRole(user.getRole()));
            }
            return;
        }

        if (isPublic(path)) {
            if (user != null && ("/Login".equals(path) || "/Register".equals(path)
                    || "/pages/login.jsp".equals(path) || "/pages/signup.jsp".equals(path))) {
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

        chain.doFilter(request, response);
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

    private String dashboardForRole(String role) {
        if ("ADMIN".equals(role)) {
            return "/AdminDashboard";
        }
        if ("COMPANY".equals(role)) {
            return "/CompanyDashboard";
        }
        return "/StudentDashboard";
    }
}
