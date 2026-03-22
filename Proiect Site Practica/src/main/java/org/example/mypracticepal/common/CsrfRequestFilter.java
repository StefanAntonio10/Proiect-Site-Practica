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

@WebFilter("/*")
public class CsrfRequestFilter implements Filter {

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {

        HttpServletRequest httpRequest = (HttpServletRequest) request;
        HttpServletResponse httpResponse = (HttpServletResponse) response;
        String path = extractPath(httpRequest);

        if (isSafeMethod(httpRequest.getMethod())) {
            if (shouldIssueToken(path)) {
                CsrfTokenManager.ensureToken(httpRequest.getSession(true));
            }
            chain.doFilter(request, response);
            return;
        }

        if (!requiresProtection(httpRequest.getMethod(), path)) {
            chain.doFilter(request, response);
            return;
        }

        HttpSession session = httpRequest.getSession(false);
        String expectedToken = session == null ? null : (String) session.getAttribute(CsrfTokenManager.SESSION_ATTRIBUTE);
        String providedToken = httpRequest.getParameter(CsrfTokenManager.REQUEST_PARAMETER);
        if (providedToken == null || providedToken.isBlank()) {
            providedToken = httpRequest.getHeader(CsrfTokenManager.HEADER_NAME);
        }

        if (expectedToken == null || !expectedToken.equals(providedToken)) {
            httpResponse.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        chain.doFilter(request, response);
    }

    private boolean requiresProtection(String method, String path) {
        return ("POST".equalsIgnoreCase(method)
                || "PUT".equalsIgnoreCase(method)
                || "PATCH".equalsIgnoreCase(method)
                || "DELETE".equalsIgnoreCase(method))
                && !path.startsWith("/chat/");
    }

    private boolean shouldIssueToken(String path) {
        return !path.startsWith("/assets/")
                && !path.startsWith("/webjars/")
                && !path.startsWith("/chat/")
                && !"/JobBanner".equals(path)
                && !"/StudentPhoto".equals(path)
                && !"/DownloadCV".equals(path);
    }

    private boolean isSafeMethod(String method) {
        return "GET".equalsIgnoreCase(method)
                || "HEAD".equalsIgnoreCase(method)
                || "OPTIONS".equalsIgnoreCase(method);
    }

    private String extractPath(HttpServletRequest request) {
        String contextPath = request.getContextPath();
        return request.getRequestURI().substring(contextPath.length());
    }
}
