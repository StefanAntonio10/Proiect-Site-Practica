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
import org.example.mypracticepal.entities.Application;
import org.example.mypracticepal.entities.JobPosting;
import org.example.mypracticepal.entities.User;

import java.io.IOException;
import java.text.Normalizer;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.Collections;
import java.util.HashMap;
import java.util.HashSet;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Set;

@WebServlet(name = "Listings", value = "/Listings")
public class Listings extends HttpServlet {

    private static final int PAGE_SIZE = 6;

    @Inject
    private ApplicationBean applicationBean;

    @Inject
    private JobPostingBean jobPostingBean;

    @Inject
    private UserBean userBean;

    @Inject
    private SystemSettingBean systemSettingBean;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        List<JobPosting> openJobs = jobPostingBean.findAllOpen();

        String textQuery = trimToNull(request.getParameter("q"));
        String selectedSkill = trimToNull(request.getParameter("skill"));
        String locationQuery = trimToNull(request.getParameter("location"));

        Set<String> availabilityFilter = normalizeOptionSet(
                request.getParameterValues("availability"),
                "Internship",
                "Part-time",
                "Full-time"
        );
        Set<String> workModeFilter = normalizeOptionSet(
                request.getParameterValues("workMode"),
                "Remote",
                "Onsite",
                "Hybrid"
        );

        String normalizedTextQuery = normalizeText(textQuery);
        String normalizedLocationQuery = normalizeText(locationQuery);
        List<SkillOption> skillOptions = collectSkillOptions(openJobs);

        List<JobPosting> filteredJobs = new ArrayList<>();
        for (JobPosting job : openJobs) {
            if (!matchesText(job, normalizedTextQuery)) {
                continue;
            }
            if (!matchesLocation(job, normalizedLocationQuery)) {
                continue;
            }
            if (!matchesOptions(job.getAvailability(), availabilityFilter)) {
                continue;
            }
            if (!matchesOptions(job.getWorkMode(), workModeFilter)) {
                continue;
            }
            if (selectedSkill != null && !jobHasSkill(job, selectedSkill)) {
                continue;
            }
            filteredJobs.add(job);
        }

        int totalItems = filteredJobs.size();
        int totalPages = Math.max(1, (int) Math.ceil(totalItems / (double) PAGE_SIZE));
        int currentPage = parsePage(request.getParameter("page"), totalPages);

        int fromIndex = (currentPage - 1) * PAGE_SIZE;
        int toIndex = Math.min(fromIndex + PAGE_SIZE, totalItems);
        List<JobPosting> pageJobs = totalItems == 0 ? Collections.emptyList() : filteredJobs.subList(fromIndex, toIndex);

        LocalDate today = LocalDate.now();
        Map<Long, Boolean> expiredDeadlines = new HashMap<>();
        Map<Long, Boolean> nearDeadlines = new HashMap<>();

        for (JobPosting job : pageJobs) {
            LocalDate deadline = job.getDeadline();
            boolean expired = deadline != null && today.isAfter(deadline);
            boolean near = !expired && deadline != null && !deadline.isAfter(today.plusDays(3));
            expiredDeadlines.put(job.getId(), expired);
            nearDeadlines.put(job.getId(), near);
        }

        request.setAttribute("jobPostings", pageJobs);
        request.setAttribute("expiredDeadlines", expiredDeadlines);
        request.setAttribute("nearDeadlines", nearDeadlines);
        request.setAttribute("skillOptions", skillOptions);

        request.setAttribute("query", textQuery);
        request.setAttribute("filterSkill", selectedSkill);
        request.setAttribute("filterLocation", locationQuery);
        request.setAttribute("filterAvailability", joinOptions(availabilityFilter));
        request.setAttribute("filterWorkMode", joinOptions(workModeFilter));

        request.setAttribute("currentPage", currentPage);
        request.setAttribute("totalPages", totalPages);
        request.setAttribute("hasPrev", currentPage > 1);
        request.setAttribute("hasNext", currentPage < totalPages);

        request.setAttribute("applicationDeadline", systemSettingBean.getApplicationDeadline());

        UserDto user = (UserDto) request.getSession().getAttribute("user");
        if (user != null && "STUDENT".equals(user.getRole())) {
            User student = userBean.findByEmail(user.getEmail());
            if (student != null) {
                Map<Long, String> applicationStatuses = new HashMap<>();
                Map<Long, String> interviewResults = new HashMap<>();
                Map<Long, String> finalGrades = new HashMap<>();
                List<Application> applications = applicationBean.listByStudent(student.getId());
                for (Application app : applications) {
                    Long jobId = app.getJob().getId();
                    applicationStatuses.put(jobId, app.getStatus().name());
                    if (app.getInterviewResult() != null && !app.getInterviewResult().isBlank()) {
                        interviewResults.put(jobId, app.getInterviewResult());
                    }
                    if (app.getFinalGrade() != null && !app.getFinalGrade().isBlank()) {
                        finalGrades.put(jobId, app.getFinalGrade());
                    }
                }
                request.setAttribute("applicationStatuses", applicationStatuses);
                request.setAttribute("interviewResults", interviewResults);
                request.setAttribute("finalGrades", finalGrades);
            }
        }

        request.getRequestDispatcher("/pages/listings.jsp").forward(request, response);
    }

    private int parsePage(String raw, int totalPages) {
        try {
            int page = Integer.parseInt(raw);
            if (page < 1) {
                return 1;
            }
            return Math.min(page, totalPages);
        } catch (Exception e) {
            return 1;
        }
    }

    private String trimToNull(String value) {
        if (value == null) {
            return null;
        }
        String trimmed = value.trim();
        return trimmed.isEmpty() ? null : trimmed;
    }

    private Set<String> normalizeOptionSet(String[] values, String... allowed) {
        if (values == null || values.length == 0) {
            return Collections.emptySet();
        }
        Set<String> allowedSet = new HashSet<>();
        Collections.addAll(allowedSet, allowed);
        Set<String> selected = new HashSet<>();
        for (String value : values) {
            String trimmed = trimToNull(value);
            if (trimmed != null && allowedSet.contains(trimmed)) {
                selected.add(trimmed);
            }
        }
        return selected;
    }

    private String joinOptions(Set<String> values) {
        if (values == null || values.isEmpty()) {
            return "";
        }
        StringBuilder builder = new StringBuilder();
        for (String value : values) {
            if (builder.length() > 0) {
                builder.append(", ");
            }
            builder.append(value);
        }
        return builder.toString();
    }

    private boolean matchesOptions(String rawOptions, Set<String> filters) {
        if (filters == null || filters.isEmpty()) {
            return true;
        }
        if (rawOptions == null || rawOptions.isBlank()) {
            return false;
        }
        Set<String> jobOptions = parseCommaSeparated(rawOptions);
        for (String filter : filters) {
            for (String option : jobOptions) {
                if (option.equalsIgnoreCase(filter)) {
                    return true;
                }
            }
        }
        return false;
    }

    private Set<String> parseCommaSeparated(String raw) {
        if (raw == null || raw.isBlank()) {
            return Collections.emptySet();
        }
        Set<String> result = new HashSet<>();
        String[] parts = raw.split(",");
        for (String part : parts) {
            String trimmed = trimToNull(part);
            if (trimmed != null) {
                result.add(trimmed);
            }
        }
        return result;
    }

    private boolean matchesText(JobPosting job, String normalizedQuery) {
        if (normalizedQuery == null || normalizedQuery.isBlank()) {
            return true;
        }

        String title = normalizeText(job.getTitle());
        String description = normalizeText(job.getDescription());
        String company = normalizeText(job.getCompany() == null ? null : job.getCompany().getFullName());
        String skills = normalizeText(job.getSkills());

        return title.contains(normalizedQuery)
                || description.contains(normalizedQuery)
                || company.contains(normalizedQuery)
                || skills.contains(normalizedQuery);
    }

    private boolean matchesLocation(JobPosting job, String normalizedQuery) {
        if (normalizedQuery == null || normalizedQuery.isBlank()) {
            return true;
        }
        String location = job.getLocation();
        if (location == null || location.isBlank()) {
            return false;
        }
        String normalizedLocation = normalizeText(location);
        return normalizedLocation.contains(normalizedQuery);
    }

    private String normalizeText(String raw) {
        if (raw == null) {
            return "";
        }
        String withoutDiacritics = stripDiacritics(raw);
        String lowered = withoutDiacritics.toLowerCase(Locale.ROOT);
        String cleaned = lowered.replaceAll("[^\\p{Alnum}\\s]", " ");
        return cleaned.replaceAll("\\s+", " ").trim();
    }

    private String stripDiacritics(String raw) {
        String normalized = Normalizer.normalize(raw, Normalizer.Form.NFD);
        return normalized.replaceAll("\\p{M}+", "");
    }

    private List<SkillOption> collectSkillOptions(List<JobPosting> jobs) {
        Map<String, SkillOption> options = new LinkedHashMap<>();
        for (JobPosting job : jobs) {
            User company = job.getCompany();
            String companyName = company != null ? trimToNull(company.getFullName()) : null;
            String companyId = company != null && company.getId() != null ? company.getId().toString() : null;
            for (String skill : splitSkills(job.getSkills())) {
                String value = companyId != null ? skill + "::" + companyId : skill;
                String label = companyName != null ? skill + " (" + companyName + ")" : skill;
                options.putIfAbsent(value, new SkillOption(value, label));
            }
        }
        return new ArrayList<>(options.values());
    }

    private boolean jobHasSkill(JobPosting job, String selectedSkill) {
        if (selectedSkill == null || selectedSkill.isBlank()) {
            return true;
        }

        String skillFilter = selectedSkill;
        Long companyFilterId = null;
        int delimiterIndex = selectedSkill.lastIndexOf("::");
        if (delimiterIndex > 0) {
            String maybeSkill = selectedSkill.substring(0, delimiterIndex).trim();
            String maybeCompanyId = selectedSkill.substring(delimiterIndex + 2).trim();
            if (!maybeSkill.isEmpty() && !maybeCompanyId.isEmpty()) {
                try {
                    companyFilterId = Long.parseLong(maybeCompanyId);
                    skillFilter = maybeSkill;
                } catch (NumberFormatException ignored) {
                }
            }
        }

        if (companyFilterId != null) {
            User company = job.getCompany();
            if (company == null || company.getId() == null || !company.getId().equals(companyFilterId)) {
                return false;
            }
        }

        for (String skill : splitSkills(job.getSkills())) {
            if (skill.equals(skillFilter)) {
                return true;
            }
        }
        return false;
    }

    private List<String> splitSkills(String raw) {
        if (raw == null || raw.isBlank()) {
            return Collections.emptyList();
        }
        List<String> skills = new ArrayList<>();
        String[] parts = raw.split(",");
        for (String part : parts) {
            String trimmed = trimToNull(part);
            if (trimmed != null) {
                skills.add(trimmed);
            }
        }
        return skills;
    }

    public static class SkillOption {
        private final String value;
        private final String label;

        private SkillOption(String value, String label) {
            this.value = value;
            this.label = label;
        }

        public String getValue() {
            return value;
        }

        public String getLabel() {
            return label;
        }
    }
}
