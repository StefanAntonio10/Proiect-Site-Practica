package org.example.mypracticepal.servlets;

import jakarta.inject.Inject;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.example.mypracticepal.common.FileUploadUtil;
import org.example.mypracticepal.ejb.JobPostingBean;
import org.example.mypracticepal.entities.JobPosting;

import java.io.IOException;
import java.io.OutputStream;

@WebServlet(name = "JobBannerServlet", value = "/JobBanner")
public class JobBannerServlet extends HttpServlet {

    @Inject
    private JobPostingBean jobPostingBean;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        Long jobId = parseId(request.getParameter("jobId"));
        if (jobId == null) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }

        JobPosting job = jobPostingBean.findById(jobId);
        if (job == null || job.getBannerContent() == null || job.getBannerContent().length == 0) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }

        String contentType = FileUploadUtil.normalizeContentType(job.getBannerContentType(), "image/jpeg");

        String fileName = FileUploadUtil.sanitizeFileName(job.getBannerPath());

        response.setContentType(contentType);
        response.setHeader("Content-Disposition", "inline; filename=\"" + fileName + "\"");
        response.setContentLength(job.getBannerContent().length);
        response.setHeader("Accept-Ranges", "none");

        try (OutputStream outputStream = response.getOutputStream()) {
            outputStream.write(job.getBannerContent());
            outputStream.flush();
        }
    }

    private Long parseId(String raw) {
        try {
            return Long.parseLong(raw);
        } catch (Exception e) {
            return null;
        }
    }
}
