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
import org.example.mypracticepal.entities.JobPosting;
import org.example.mypracticepal.entities.User;

import java.io.IOException;
import java.time.LocalDate;

@WebServlet(name = "EditJob", value = "/EditJob")
@MultipartConfig(
        fileSizeThreshold = 1024 * 1024,
        maxFileSize = 1024 * 1024 * 5,
        maxRequestSize = 1024 * 1024 * 10
)
public class EditJob extends HttpServlet {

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

        Long jobId = parseId(request.getParameter("jobId"));
        if (jobId == null) {
            response.sendRedirect(request.getContextPath() + "/CompanyDashboard?error=missing_job");
            return;
        }

        User company = userBean.findByEmail(user.getEmail());
        JobPosting job = jobPostingBean.findById(jobId);
        if (company == null || job == null || !job.getCompany().getId().equals(company.getId())) {
            response.sendRedirect(request.getContextPath() + "/CompanyDashboard?error=unauthorized");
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
        Integer maxStudents = parsePositiveInt(request.getParameter("maxStudents"), 1);
        Integer targetStudyYear = parseStudyYear(request.getParameter("targetStudyYear"));
        Integer internshipWeeks = parsePositiveInt(request.getParameter("internshipWeeks"), 8);

        String deadlineParam = request.getParameter("deadline");
        BannerUpload banner = extractBanner(request.getPart("bannerFile"));
        String status = request.getParameter("status");

        if (deadlineParam != null && !deadlineParam.isBlank()) {
            try {
                job.setDeadline(LocalDate.parse(deadlineParam));
            } catch (Exception ignored) {
            }
        }

        if (title != null) {
            job.setTitle(title);
        }
        job.setDescription(description);
        job.setLocation(location);
        job.setSkills(skills);
        job.setAvailability(availability);
        job.setWorkMode(workMode);
        job.setMaxStudents(maxStudents);
        job.setTargetStudyYear(targetStudyYear);
        job.setInternshipWeeks(internshipWeeks);

        if (banner != null) {
            job.setBannerPath(banner.fileName);
            job.setBannerContent(banner.content);
            job.setBannerContentType(banner.contentType);
        }
        if (status != null) {
            try {
                job.setStatus(JobPosting.Status.valueOf(status));
            } catch (IllegalArgumentException ignored) {
            }
        }

        if (!job.isInFacultyTutoring()) {
            job.setApprovalStatus(JobPosting.ApprovalStatus.PENDING);
        }

        jobPostingBean.update(job);
        response.sendRedirect(request.getContextPath() + "/CompanyDashboard?success=job_updated");
    }

    private Long parseId(String raw) {
        try {
            return Long.parseLong(raw);
        } catch (Exception e) {
            return null;
        }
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
