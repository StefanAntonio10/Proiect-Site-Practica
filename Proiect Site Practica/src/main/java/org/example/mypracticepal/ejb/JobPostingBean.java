package org.example.mypracticepal.ejb;

import jakarta.ejb.Stateless;
import jakarta.persistence.EntityManager;
import jakarta.persistence.PersistenceContext;
import org.example.mypracticepal.entities.JobPosting;
import org.example.mypracticepal.entities.User;

import java.time.LocalDate;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

@Stateless
public class JobPostingBean {

    @PersistenceContext
    private EntityManager entityManager;

    public JobPosting create(User company, String title, String description, String location,
                             String skills, String availability, String workMode,
                             String bannerPath, byte[] bannerContent, String bannerContentType,
                             LocalDate deadline) {
        return create(company, title, description, location, skills, availability, workMode,
                bannerPath, bannerContent, bannerContentType, deadline,
                1, null, false, 8);
    }

    public JobPosting create(User company, String title, String description, String location,
                             String skills, String availability, String workMode,
                             String bannerPath, byte[] bannerContent, String bannerContentType,
                             LocalDate deadline, Integer maxStudents, Integer targetStudyYear,
                             boolean inFacultyTutoring, Integer internshipWeeks) {
        JobPosting posting = new JobPosting(company, title, description, location,
                skills, availability, workMode,
                bannerPath, bannerContent, bannerContentType, deadline);
        posting.setMaxStudents(normalizePositive(maxStudents, 1));
        posting.setTargetStudyYear(normalizeStudyYear(targetStudyYear));
        posting.setInFacultyTutoring(inFacultyTutoring);
        posting.setInternshipWeeks(normalizePositive(internshipWeeks, 8));

        if (inFacultyTutoring) {
            posting.setApprovalStatus(JobPosting.ApprovalStatus.APPROVED);
        } else {
            posting.setApprovalStatus(JobPosting.ApprovalStatus.PENDING);
        }

        entityManager.persist(posting);
        return posting;
    }

    public List<JobPosting> findByCompany(Long companyId) {
        return entityManager.createQuery(
                        "SELECT j FROM JobPosting j WHERE j.company.id = :cid ORDER BY j.postedAt DESC",
                        JobPosting.class)
                .setParameter("cid", companyId)
                .getResultList();
    }

    public List<JobPosting> findAllOpen() {
        return entityManager.createQuery(
                        "SELECT j FROM JobPosting j JOIN FETCH j.company c " +
                                "WHERE (j.status = :open OR j.status IS NULL) " +
                                "  AND j.approvalStatus = :approved " +
                                "  AND c.approvalStatus = :approvedCompany " +
                                "  AND j.inFacultyTutoring = false " +
                                "ORDER BY j.postedAt DESC",
                        JobPosting.class)
                .setParameter("open", JobPosting.Status.OPEN)
                .setParameter("approved", JobPosting.ApprovalStatus.APPROVED)
                .setParameter("approvedCompany", User.ApprovalStatus.APPROVED)
                .getResultList();
    }

    public List<JobPosting> findPendingApproval() {
        return entityManager.createQuery(
                        "SELECT j FROM JobPosting j JOIN FETCH j.company c " +
                                "WHERE j.approvalStatus = :pending ORDER BY j.postedAt DESC",
                        JobPosting.class)
                .setParameter("pending", JobPosting.ApprovalStatus.PENDING)
                .getResultList();
    }

    public List<JobPosting> findOpenTutoringPositions() {
        return entityManager.createQuery(
                        "SELECT j FROM JobPosting j JOIN FETCH j.company c " +
                                "WHERE j.inFacultyTutoring = true " +
                                "  AND j.approvalStatus = :approved " +
                                "  AND (j.status = :open OR j.status IS NULL) " +
                                "ORDER BY j.postedAt DESC",
                        JobPosting.class)
                .setParameter("approved", JobPosting.ApprovalStatus.APPROVED)
                .setParameter("open", JobPosting.Status.OPEN)
                .getResultList();
    }

    public Map<Integer, Long> countApprovedPositionsByStudyYear() {
        List<Object[]> rows = entityManager.createQuery(
                        "SELECT j.targetStudyYear, COUNT(j) FROM JobPosting j " +
                                "WHERE j.approvalStatus = :approved " +
                                "  AND j.inFacultyTutoring = false " +
                                "GROUP BY j.targetStudyYear " +
                                "ORDER BY j.targetStudyYear",
                        Object[].class)
                .setParameter("approved", JobPosting.ApprovalStatus.APPROVED)
                .getResultList();

        Map<Integer, Long> result = new LinkedHashMap<>();
        for (Object[] row : rows) {
            Integer year = (Integer) row[0];
            Long count = (Long) row[1];
            result.put(year, count);
        }
        return result;
    }

    public JobPosting findById(Long id) {
        List<JobPosting> result = entityManager.createQuery(
                        "SELECT j FROM JobPosting j JOIN FETCH j.company WHERE j.id = :id",
                        JobPosting.class)
                .setParameter("id", id)
                .setMaxResults(1)
                .getResultList();
        return result.isEmpty() ? null : result.get(0);
    }

    public void update(JobPosting posting) {
        entityManager.merge(posting);
    }

    public void moderateApproval(Long jobId, JobPosting.ApprovalStatus approvalStatus) {
        JobPosting posting = findById(jobId);
        if (posting == null || approvalStatus == null) {
            return;
        }
        posting.setApprovalStatus(approvalStatus);
        if (approvalStatus == JobPosting.ApprovalStatus.REJECTED) {
            posting.setStatus(JobPosting.Status.CLOSED);
        }
        if (approvalStatus == JobPosting.ApprovalStatus.APPROVED && posting.getStatus() == JobPosting.Status.CLOSED) {
            posting.setStatus(JobPosting.Status.OPEN);
        }
        entityManager.merge(posting);
    }

    public void deleteForced(Long id) {
        JobPosting posting = findById(id);
        if (posting != null) {
            entityManager.createQuery("DELETE FROM Application a WHERE a.job.id = :jid")
                    .setParameter("jid", id)
                    .executeUpdate();
            entityManager.remove(posting);
        }
    }

    public void delete(Long id, Long companyId) {
        JobPosting posting = findById(id);
        if (posting != null && posting.getCompany().getId().equals(companyId)) {
            entityManager.createQuery("DELETE FROM Application a WHERE a.job.id = :jid")
                    .setParameter("jid", id)
                    .executeUpdate();
            entityManager.remove(posting);
        }
    }

    private Integer normalizePositive(Integer value, int fallback) {
        if (value == null || value < 1) {
            return fallback;
        }
        return value;
    }

    private Integer normalizeStudyYear(Integer year) {
        if (year == null || year < 1 || year > 6) {
            return null;
        }
        return year;
    }
}
