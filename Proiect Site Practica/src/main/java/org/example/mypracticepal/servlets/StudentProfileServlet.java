package org.example.mypracticepal.servlets;

import jakarta.inject.Inject;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.Part;
import org.example.mypracticepal.common.FileUploadUtil;
import org.example.mypracticepal.common.UserDto;
import org.example.mypracticepal.ejb.UserBean;
import org.example.mypracticepal.entities.StudentProfile;

import java.io.IOException;
import java.util.HashSet;
import java.util.Set;

@WebServlet(name = "StudentProfileServlet", value = "/StudentProfile")
@MultipartConfig(
        fileSizeThreshold = 1024 * 1024,
        maxFileSize = 1024 * 1024 * 5,
        maxRequestSize = 1024 * 1024 * 10
)
public class StudentProfileServlet extends HttpServlet {

    @Inject
    private UserBean userBean;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        UserDto sessionUser = (UserDto) request.getSession().getAttribute("user");
        if (sessionUser == null || !"STUDENT".equals(sessionUser.getRole())) {
            response.sendRedirect(request.getContextPath() + "/Login");
            return;
        }

        StudentProfile profile = userBean.getStudentProfileByEmail(sessionUser.getEmail());
        request.setAttribute("profile", profile);
        request.getRequestDispatcher("/pages/student_profile.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        UserDto sessionUser = (UserDto) request.getSession().getAttribute("user");
        if (sessionUser == null || !"STUDENT".equals(sessionUser.getRole())) {
            response.sendRedirect(request.getContextPath() + "/Login");
            return;
        }

        String bio = trimToNull(request.getParameter("bio"));
        String skills = trimToNull(request.getParameter("skills"));
        String displayName = trimToNull(request.getParameter("displayName"));
        Integer age = normalizeAge(parseInteger(request.getParameter("age")));
        String city = trimToNull(request.getParameter("city"));
        String country = trimToNull(request.getParameter("country"));
        String faculty = trimToNull(request.getParameter("faculty"));
        String specialization = trimToNull(request.getParameter("specialization"));
        String studyCycle = normalizeOption(
                trimToNull(request.getParameter("studyCycle")),
                "Licenta",
                "Master"
        );
        Integer studyYear = normalizeStudyYear(parseInteger(request.getParameter("studyYear")));
        String availability = normalizeMultiOption(
                request.getParameterValues("availability"),
                "Internship",
                "Part-time",
                "Full-time"
        );
        String workMode = normalizeMultiOption(
                request.getParameterValues("workMode"),
                "Remote",
                "Onsite",
                "Hybrid"
        );

        String facultyEmail = sessionUser.getEmail();
        String personalEmail = trimToNull(request.getParameter("personalEmail"));
        if (personalEmail != null && !isEmailLike(personalEmail)) {
            response.sendRedirect(request.getContextPath() + "/StudentProfile?error=invalid_email");
            return;
        }

        String phone = trimToNull(request.getParameter("phone"));
        String externalLinkType = normalizeOption(
                trimToNull(request.getParameter("externalLinkType")),
                "GitHub",
                "LinkedIn",
                "Portofoliu"
        );
        String externalLinkUrl = trimToNull(request.getParameter("externalLinkUrl"));
        if (externalLinkUrl == null) {
            externalLinkType = null;
        }

        Part cvPart = request.getPart("cvFile");
        Part photoPart = request.getPart("profilePhoto");

        String fileName = null;
        byte[] fileContent = null;
        String photoFileName = null;
        String photoContentType = null;
        byte[] photoContent = null;

        if (photoPart != null && photoPart.getSize() > 0) {
            photoContent = FileUploadUtil.readImage(photoPart);
            if (photoContent == null) {
                response.sendRedirect(request.getContextPath() + "/StudentProfile?error=invalid_photo");
                return;
            }
            photoFileName = FileUploadUtil.sanitizeFileName(photoPart.getSubmittedFileName());
            photoContentType = FileUploadUtil.normalizeContentType(photoPart.getContentType(), "image/jpeg");
        }

        if (cvPart != null && cvPart.getSize() > 0) {
            fileContent = FileUploadUtil.readPdf(cvPart);
            if (fileContent == null) {
                response.sendRedirect(request.getContextPath() + "/StudentProfile?error=invalid_cv");
                return;
            }
            fileName = FileUploadUtil.sanitizeFileName(cvPart.getSubmittedFileName());
        }

        userBean.updateStudentProfile(
                sessionUser.getEmail(),
                bio,
                skills,
                displayName,
                age,
                city,
                country,
                faculty,
                specialization,
                studyCycle,
                studyYear,
                availability,
                workMode,
                facultyEmail,
                personalEmail,
                phone,
                externalLinkType,
                externalLinkUrl,
                fileName,
                fileContent,
                photoFileName,
                photoContentType,
                photoContent
        );

        response.sendRedirect(request.getContextPath() + "/StudentProfile?success=true");
    }

    private Integer parseInteger(String value) {
        if (value == null || value.isBlank()) {
            return null;
        }
        try {
            return Integer.parseInt(value);
        } catch (NumberFormatException exception) {
            return null;
        }
    }

    private Integer normalizeAge(Integer age) {
        if (age == null || age < 0 || age > 120) {
            return null;
        }
        return age;
    }

    private Integer normalizeStudyYear(Integer year) {
        if (year == null || year < 1 || year > 6) {
            return null;
        }
        return year;
    }

    private String trimToNull(String value) {
        if (value == null) {
            return null;
        }
        String trimmed = value.trim();
        return trimmed.isEmpty() ? null : trimmed;
    }

    private String normalizeOption(String value, String... allowed) {
        if (value == null) {
            return null;
        }
        for (String option : allowed) {
            if (option.equals(value)) {
                return option;
            }
        }
        return null;
    }

    private String normalizeMultiOption(String[] values, String... allowed) {
        if (values == null || values.length == 0) {
            return null;
        }
        Set<String> selected = new HashSet<>();
        for (String value : values) {
            String trimmed = trimToNull(value);
            if (trimmed != null) {
                selected.add(trimmed);
            }
        }
        if (selected.isEmpty()) {
            return null;
        }
        StringBuilder normalized = new StringBuilder();
        for (String option : allowed) {
            if (selected.contains(option)) {
                if (normalized.length() > 0) {
                    normalized.append(", ");
                }
                normalized.append(option);
            }
        }
        return normalized.length() == 0 ? null : normalized.toString();
    }

    private boolean isEmailLike(String email) {
        int at = email.indexOf('@');
        int dot = email.lastIndexOf('.');
        return at > 0 && dot > at + 1 && dot < email.length() - 1;
    }
}
