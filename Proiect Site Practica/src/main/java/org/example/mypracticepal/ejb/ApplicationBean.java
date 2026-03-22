package org.example.mypracticepal.ejb;

import jakarta.ejb.Stateless;
import jakarta.persistence.EntityManager;
import jakarta.persistence.PersistenceException;
import jakarta.persistence.PersistenceContext;
import org.example.mypracticepal.common.ApplicationPolicy;
import org.example.mypracticepal.entities.Application;
import org.example.mypracticepal.entities.JobPosting;
import org.example.mypracticepal.entities.User;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;

@Stateless
public class ApplicationBean {

    @PersistenceContext
    private EntityManager entityManager;

    public Application apply(JobPosting job, User student, String coverLetter) {
        Optional<Application> existing = findByStudentAndJob(student.getId(), job.getId());
        if (existing.isPresent()) {
            return existing.get();
        }

        Application application = new Application(job, student, coverLetter);
        try {
            entityManager.persist(application);
            entityManager.flush();
            return application;
        } catch (PersistenceException exception) {
            return findByStudentAndJob(student.getId(), job.getId()).orElseThrow(() -> exception);
        }
    }

    public List<Application> listByJob(Long jobId) {
        return entityManager.createQuery(
                        "SELECT a FROM Application a JOIN FETCH a.student WHERE a.job.id = :jid ORDER BY a.appliedAt DESC",
                        Application.class)
                .setParameter("jid", jobId)
                .getResultList();
    }

    public List<Application> listByStudent(Long studentId) {
        return entityManager.createQuery(
                        "SELECT a FROM Application a JOIN FETCH a.job j JOIN FETCH j.company WHERE a.student.id = :sid ORDER BY a.appliedAt DESC",
                        Application.class)
                .setParameter("sid", studentId)
                .getResultList();
    }

    public List<Application> listForAdminMonitoring() {
        return entityManager.createQuery(
                        "SELECT a FROM Application a " +
                                "JOIN FETCH a.student s " +
                                "JOIN FETCH a.job j " +
                                "JOIN FETCH j.company c " +
                                "WHERE a.interviewSummary IS NOT NULL " +
                                "   OR a.interviewResult IS NOT NULL " +
                                "   OR a.finalGrade IS NOT NULL " +
                                "   OR a.status = :accepted " +
                                "ORDER BY a.appliedAt DESC",
                        Application.class)
                .setParameter("accepted", Application.Status.ACCEPTED)
                .getResultList();
    }

    public List<Application> listForGradeExport() {
        return entityManager.createQuery(
                        "SELECT a FROM Application a " +
                                "JOIN FETCH a.student s " +
                                "JOIN FETCH a.job j " +
                                "JOIN FETCH j.company c " +
                                "WHERE a.status = :accepted " +
                                "ORDER BY s.fullName ASC, j.title ASC",
                        Application.class)
                .setParameter("accepted", Application.Status.ACCEPTED)
                .getResultList();
    }

    public Optional<Application> findByStudentAndJob(Long studentId, Long jobId) {
        List<Application> result = entityManager.createQuery(
                        "SELECT a FROM Application a WHERE a.student.id = :sid AND a.job.id = :jid",
                        Application.class)
                .setParameter("sid", studentId)
                .setParameter("jid", jobId)
                .setMaxResults(1)
                .getResultList();
        return result.isEmpty() ? Optional.empty() : Optional.of(result.get(0));
    }

    public Optional<Application> findWithJob(Long applicationId) {
        List<Application> result = entityManager.createQuery(
                        "SELECT a FROM Application a JOIN FETCH a.student s JOIN FETCH a.job j JOIN FETCH j.company WHERE a.id = :aid",
                        Application.class)
                .setParameter("aid", applicationId)
                .setMaxResults(1)
                .getResultList();
        return result.isEmpty() ? Optional.empty() : Optional.of(result.get(0));
    }

    public void updateStatus(Long applicationId, Application.Status status) {
        Application application = entityManager.find(Application.class, applicationId);
        if (application != null) {
            application.setStatus(status);
            if (status == Application.Status.ACCEPTED) {
                closeJobIfFull(application.getJob());
            }
            entityManager.merge(application);
        }
    }

    public void updateEvaluation(Long applicationId,
                                 Application.Status status,
                                 String interviewSummary,
                                 String interviewResult,
                                 String finalGrade) {
        Application application = entityManager.find(Application.class, applicationId);
        if (application == null) {
            return;
        }

        if (status != null) {
            application.setStatus(status);
        }
        application.setInterviewSummary(trimToNull(interviewSummary));
        application.setInterviewResult(trimToNull(interviewResult));

        String normalizedGrade = trimToNull(finalGrade);
        application.setFinalGrade(normalizedGrade);
        application.setGradedAt(normalizedGrade == null ? null : LocalDateTime.now());

        if (application.getStatus() == Application.Status.ACCEPTED) {
            closeJobIfFull(application.getJob());
        }

        entityManager.merge(application);
    }

    public void acceptAndResolveOthers(Long applicationId) {
        Application selected = entityManager.find(Application.class, applicationId);
        if (selected == null) {
            return;
        }

        selected.setStatus(Application.Status.ACCEPTED);
        entityManager.merge(selected);

        entityManager.createQuery(
                        "UPDATE Application a SET a.status = :rejected " +
                                "WHERE a.student.id = :sid AND a.id <> :aid")
                .setParameter("rejected", Application.Status.REJECTED)
                .setParameter("sid", selected.getStudent().getId())
                .setParameter("aid", selected.getId())
                .executeUpdate();

        closeJobIfFull(selected.getJob());
    }

    public Application assignStudentToTutoring(JobPosting tutoringJob, User student) {
        Application selected = findByStudentAndJob(student.getId(), tutoringJob.getId())
                .orElseGet(() -> {
                    Application created = new Application(tutoringJob, student,
                            "Assigned by department to in-faculty tutoring.");
                    entityManager.persist(created);
                    return created;
                });

        selected.setStatus(Application.Status.ACCEPTED);
        selected.setAssignedByDepartment(true);
        selected.setInterviewResult("Assigned by department");
        selected.setInterviewSummary("Student assigned to in-faculty tutoring due to missing external internship spot.");
        entityManager.merge(selected);

        entityManager.createQuery(
                        "UPDATE Application a SET a.status = :rejected " +
                                "WHERE a.student.id = :sid AND a.id <> :aid")
                .setParameter("rejected", Application.Status.REJECTED)
                .setParameter("sid", student.getId())
                .setParameter("aid", selected.getId())
                .executeUpdate();

        closeJobIfFull(tutoringJob);
        return selected;
    }

    public long countAcceptedForJob(Long jobId) {
        Long count = entityManager.createQuery(
                        "SELECT COUNT(a) FROM Application a WHERE a.job.id = :jid AND a.status = :accepted",
                        Long.class)
                .setParameter("jid", jobId)
                .setParameter("accepted", Application.Status.ACCEPTED)
                .getSingleResult();
        return count == null ? 0L : count;
    }

    public boolean studentHasAcceptedApplication(Long studentId) {
        Long count = entityManager.createQuery(
                        "SELECT COUNT(a) FROM Application a WHERE a.student.id = :sid AND a.status = :accepted",
                        Long.class)
                .setParameter("sid", studentId)
                .setParameter("accepted", Application.Status.ACCEPTED)
                .getSingleResult();
        return count != null && count > 0;
    }

    public void assignFinalGradeForAcceptedStudent(Long studentId, String grade) {
        if (grade == null || grade.isBlank()) {
            return;
        }
        List<Application> accepted = entityManager.createQuery(
                        "SELECT a FROM Application a WHERE a.student.id = :sid AND a.status = :accepted ORDER BY a.appliedAt DESC",
                        Application.class)
                .setParameter("sid", studentId)
                .setParameter("accepted", Application.Status.ACCEPTED)
                .setMaxResults(1)
                .getResultList();
        if (accepted.isEmpty()) {
            return;
        }

        Application application = accepted.get(0);
        application.setFinalGrade(grade.trim());
        application.setGradedAt(LocalDateTime.now());
        entityManager.merge(application);
    }

    private void closeJobIfFull(JobPosting job) {
        if (job == null || job.getId() == null) {
            return;
        }
        if (!ApplicationPolicy.hasRemainingSeats(countAcceptedForJob(job.getId()), job.getMaxStudents())) {
            job.setStatus(JobPosting.Status.CLOSED);
            entityManager.merge(job);
        }
    }

    private String trimToNull(String value) {
        if (value == null) {
            return null;
        }
        String trimmed = value.trim();
        return trimmed.isEmpty() ? null : trimmed;
    }
}
