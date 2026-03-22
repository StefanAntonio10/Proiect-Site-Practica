package org.example.mypracticepal.servlets;

import jakarta.inject.Inject;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.example.mypracticepal.common.FileUploadUtil;
import org.example.mypracticepal.common.UserDto;
import org.example.mypracticepal.ejb.UserBean;
import org.example.mypracticepal.entities.StudentProfile;

import java.io.IOException;
import java.io.OutputStream;

@WebServlet(name = "DownloadCVServlet", value = "/DownloadCV")
public class DownloadCVServlet extends HttpServlet {

    @Inject
    private UserBean userBean;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        UserDto currentUser = (UserDto) request.getSession().getAttribute("user");
        if (currentUser == null) {
            response.sendRedirect(request.getContextPath() + "/Login");
            return;
        }

        Long profileId = parseId(request.getParameter("id"));
        if (profileId == null) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }

        if (!canAccess(currentUser, profileId)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        StudentProfile profile = userBean.getProfileById(profileId);
        if (profile != null && profile.getCvContent() != null) {
            response.setContentType("application/pdf");
            response.setHeader("Content-Disposition", "inline; filename=\"" + safeFileName(profile.getCvPath(), "cv.pdf") + "\"");
            response.setContentLength(profile.getCvContent().length);
            response.setHeader("Accept-Ranges", "none");

            try (OutputStream os = response.getOutputStream()) {
                os.write(profile.getCvContent());
                os.flush();
            }
            return;
        }

        response.sendError(HttpServletResponse.SC_NOT_FOUND);
    }

    private boolean canAccess(UserDto currentUser, Long profileId) {
        if ("ADMIN".equals(currentUser.getRole()) || "COMPANY".equals(currentUser.getRole())) {
            return true;
        }
        return "STUDENT".equals(currentUser.getRole())
                && currentUser.getId() != null
                && currentUser.getId().equals(profileId);
    }

    private Long parseId(String raw) {
        try {
            return Long.parseLong(raw);
        } catch (Exception e) {
            return null;
        }
    }

    private String safeFileName(String fileName, String fallback) {
        String safeName = FileUploadUtil.sanitizeFileName(fileName);
        return safeName.contains(".") ? safeName : fallback;
    }
}
