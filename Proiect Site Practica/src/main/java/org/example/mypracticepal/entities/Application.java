package org.example.mypracticepal.entities;

import jakarta.persistence.*;

import java.time.LocalDateTime;

@Entity
@Table(
        name = "applications",
        uniqueConstraints = {
                @UniqueConstraint(name = "uk_application_job_student", columnNames = {"job_id", "student_id"})
        },
        indexes = {
                @Index(name = "idx_applications_job_status", columnList = "job_id, status"),
                @Index(name = "idx_applications_student_status", columnList = "student_id, status"),
                @Index(name = "idx_applications_applied_at", columnList = "applied_at")
        }
)
public class Application {

    public enum Status {
        APPLIED,
        IN_REVIEW,
        INTERVIEW,
        OFFERED,
        ACCEPTED,
        REJECTED
    }

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "job_id")
    private JobPosting job;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "student_id")
    private User student;

    @Column(length = 2000)
    private String coverLetter;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false)
    private Status status = Status.APPLIED;

    @Column(name = "applied_at", nullable = false)
    private LocalDateTime appliedAt = LocalDateTime.now();

    @Column(name = "interview_summary", length = 4000)
    private String interviewSummary;

    @Column(name = "interview_result", length = 255)
    private String interviewResult;

    @Column(name = "final_grade", length = 32)
    private String finalGrade;

    @Column(name = "graded_at")
    private LocalDateTime gradedAt;

    @Column(name = "assigned_by_department", nullable = false)
    private boolean assignedByDepartment = false;

    public Application() {
    }

    public Application(JobPosting job, User student, String coverLetter) {
        this.job = job;
        this.student = student;
        this.coverLetter = coverLetter;
        this.appliedAt = LocalDateTime.now();
        this.status = Status.APPLIED;
    }

    public Long getId() {
        return id;
    }

    public JobPosting getJob() {
        return job;
    }

    public void setJob(JobPosting job) {
        this.job = job;
    }

    public User getStudent() {
        return student;
    }

    public void setStudent(User student) {
        this.student = student;
    }

    public String getCoverLetter() {
        return coverLetter;
    }

    public void setCoverLetter(String coverLetter) {
        this.coverLetter = coverLetter;
    }

    public Status getStatus() {
        return status;
    }

    public void setStatus(Status status) {
        this.status = status;
    }

    public LocalDateTime getAppliedAt() {
        return appliedAt;
    }

    public void setAppliedAt(LocalDateTime appliedAt) {
        this.appliedAt = appliedAt;
    }

    public String getInterviewSummary() {
        return interviewSummary;
    }

    public void setInterviewSummary(String interviewSummary) {
        this.interviewSummary = interviewSummary;
    }

    public String getInterviewResult() {
        return interviewResult;
    }

    public void setInterviewResult(String interviewResult) {
        this.interviewResult = interviewResult;
    }

    public String getFinalGrade() {
        return finalGrade;
    }

    public void setFinalGrade(String finalGrade) {
        this.finalGrade = finalGrade;
    }

    public LocalDateTime getGradedAt() {
        return gradedAt;
    }

    public void setGradedAt(LocalDateTime gradedAt) {
        this.gradedAt = gradedAt;
    }

    public boolean isAssignedByDepartment() {
        return assignedByDepartment;
    }

    public void setAssignedByDepartment(boolean assignedByDepartment) {
        this.assignedByDepartment = assignedByDepartment;
    }
}
