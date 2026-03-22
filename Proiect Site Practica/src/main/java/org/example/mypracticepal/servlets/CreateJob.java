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
import org.example.mypracticepal.ejb.JobPostingBean;
import org.example.mypracticepal.ejb.UserBean;
import org.example.mypracticepal.entities.User;

import java.io.IOException;
import java.time.LocalDate;

@WebServlet(name = "CreateJob", value = "/CreateJob")
@MultipartConfig(
        fileSizeThreshold = 1024 * 1024,
        maxFileSize = 1024 * 1024 * 5,
        maxRequestSize = 1024 * 1024 * 10
)
public class CreateJob extends HttpServlet {

    @Inject
    private JobPostingBean jobPostingBean;

    @Inject
    private UserBean userBean;

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        UserDto user = (UserDto) request.getSession().getAttribute("user");
        if (user == null || !"COMPANY".equals(user.getRole())) {
            response.sendRedirect(request.getContextPath() + "/Login");
            return;
        }

        User company = userBean.findByEmail(user.getEmail());
        if (company == null) {
            response.sendRedirect(request.getContextPath() + "/CompanyDashboard?error=company_not_found");
            return;
        }
        if (company.getApprovalStatus() == User.ApprovalStatus.REJECTED) {
            response.sendRedirect(request.getContextPath() + "/CompanyDashboard?error=company_rejected");
            return;
        }

        String title = trimToNull(request.getParameter("title"));
        String description = trimToNull(request.getParameter("description"));
        String location = trimToNull(request.getParameter("location"));
        String skills = trimToNull(request.getParameter("skills"));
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
        String deadlineParam = request.getParameter("deadline");
        Integer maxStudents = parsePositiveInt(request.getParameter("maxStudents"), 1);
        Integer targetStudyYear = parseStudyYear(request.getParameter("targetStudyYear"));
        Integer internshipWeeks = parsePositiveInt(request.getParameter("internshipWeeks"), 8);

        BannerUpload banner = extractBanner(request.getPart("bannerFile"));

        LocalDate deadline;
        try {
            deadline = LocalDate.parse(deadlineParam);
        } catch (Exception e) {
            response.sendRedirect(request.getContextPath() + "/CompanyDashboard?error=invalid_deadline");
            return;
        }

        if (title == null) {
            response.sendRedirect(request.getContextPath() + "/CompanyDashboard?error=missing_title");
            return;
        }

        jobPostingBean.create(company, title, description, location,
                skills, availability, workMode,
                banner == null ? null : banner.fileName,
                banner == null ? null : banner.content,
                banner == null ? null : banner.contentType,
                deadline,
                maxStudents,
                targetStudyYear,
                false,
                internshipWeeks);

        response.sendRedirect(request.getContextPath() + "/CompanyDashboard?success=job_created");
    }

    private BannerUpload extractBanner(Part part) throws IOException {
        if (part == null || part.getSize() == 0) {
            return null;
        }
        byte[] content = FileUploadUtil.readImage(part);
        if (content == null || content.length == 0) {
            return null;
        }
        String fileName = FileUploadUtil.sanitizeFileName(part.getSubmittedFileName());
        String contentType = FileUploadUtil.normalizeContentType(part.getContentType(), "image/jpeg");
        return new BannerUpload(fileName, content, contentType);
    }

    private String trimToNull(String value) {
        if (value == null) {
            return null;
        }
        String trimmed = value.trim();
        return trimmed.isEmpty() ? null : trimmed;
    }

    private String normalizeMultiOption(String[] values, String... allowed) {
        if (values == null || values.length == 0) {
            return null;
        }
        java.util.Set<String> selected = new java.util.HashSet<>();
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

    private Integer parsePositiveInt(String raw, int fallback) {
        try {
            int value = Integer.parseInt(raw);
            return value < 1 ? fallback : value;
        } catch (Exception e) {
            return fallback;
        }
    }

    private Integer parseStudyYear(String raw) {
        try {
            int year = Integer.parseInt(raw);
            return (year < 1 || year > 6) ? null : year;
        } catch (Exception e) {
            return null;
        }
    }

    private static class BannerUpload {
        private final String fileName;
        private final byte[] content;
        private final String contentType;

        private BannerUpload(String fileName, byte[] content, String contentType) {
            this.fileName = fileName;
            this.content = content;
            this.contentType = contentType;
        }
    }
}
