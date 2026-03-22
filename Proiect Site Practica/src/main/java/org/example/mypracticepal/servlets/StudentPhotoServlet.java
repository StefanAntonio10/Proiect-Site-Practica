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

@WebServlet(name = "StudentPhotoServlet", value = "/StudentPhoto")
public class StudentPhotoServlet extends HttpServlet {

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
        if (profile != null && profile.getProfilePhotoContent() != null) {
            String contentType = FileUploadUtil.normalizeContentType(profile.getProfilePhotoType(), "image/jpeg");
            response.setContentType(contentType);
            response.setContentLength(profile.getProfilePhotoContent().length);
            if (profile.getProfilePhotoName() != null) {
                response.setHeader("Content-Disposition", "inline; filename=\"" + FileUploadUtil.sanitizeFileName(profile.getProfilePhotoName()) + "\"");
            }
            response.setHeader("Accept-Ranges", "none");
            try (OutputStream os = response.getOutputStream()) {
                os.write(profile.getProfilePhotoContent());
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
        } catch (NumberFormatException e) {
            return null;
        }
    }
}
