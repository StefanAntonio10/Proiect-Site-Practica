package org.example.mypracticepal.entities;

import jakarta.persistence.*;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

@Entity
@Table(
        name = "job_postings",
        indexes = {
                @Index(name = "idx_jobs_company_posted", columnList = "company_id, posted_at"),
                @Index(name = "idx_jobs_listing_state", columnList = "approval_status, status, in_faculty_tutoring, posted_at"),
                @Index(name = "idx_jobs_target_year", columnList = "target_study_year, approval_status")
        }
)
public class JobPosting {

    public enum Status {
        OPEN,
        CLOSED
    }

    public enum ApprovalStatus {
        PENDING,
        APPROVED,
        REJECTED
    }

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "company_id")
    private User company;

    @Column(nullable = false)
    private String title;

    @Column(length = 2000)
    private String description;

    private String location;

    @Column(length = 1000)
    private String skills;

    private String availability;

    @Column(name = "work_mode")
    private String workMode;

    @Column(name = "banner_path", length = 255)
    private String bannerPath;

    @Lob
    @Column(name = "banner_content", columnDefinition = "LONGBLOB")
    private byte[] bannerContent;

    @Column(name = "banner_content_type", length = 100)
    private String bannerContentType;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false)
    private Status status = Status.OPEN;

    @Enumerated(EnumType.STRING)
    @Column(name = "approval_status", nullable = false)
    private ApprovalStatus approvalStatus = ApprovalStatus.PENDING;

    @Column(name = "posted_at", nullable = false)
    private LocalDateTime postedAt = LocalDateTime.now();

    @Column(name = "deadline", nullable = false)
    private LocalDate deadline;

    @Column(name = "max_students", nullable = false)
    private Integer maxStudents = 1;

    @Column(name = "target_study_year")
    private Integer targetStudyYear;

    @Column(name = "in_faculty_tutoring", nullable = false)
    private boolean inFacultyTutoring = false;

    @Column(name = "internship_weeks", nullable = false)
    private Integer internshipWeeks = 8;

    @OneToMany(mappedBy = "job", cascade = CascadeType.ALL, orphanRemoval = true)
    private List<Application> applications = new ArrayList<>();

    public JobPosting() {
    }

    public JobPosting(User company, String title, String description, String location,
                      String skills, String availability, String workMode,
                      String bannerPath, byte[] bannerContent, String bannerContentType,
                      LocalDate deadline) {
        this.company = company;
        this.title = title;
        this.description = description;
        this.location = location;
        this.skills = skills;
        this.availability = availability;
        this.workMode = workMode;
        this.bannerPath = bannerPath;
        this.bannerContent = bannerContent;
        this.bannerContentType = bannerContentType;
        this.deadline = deadline;
        this.status = Status.OPEN;
        this.approvalStatus = ApprovalStatus.PENDING;
        this.postedAt = LocalDateTime.now();
    }

    public Long getId() {
        return id;
    }

    public User getCompany() {
        return company;
    }

    public void setCompany(User company) {
        this.company = company;
    }

    public String getTitle() {
        return title;
    }

    public void setTitle(String title) {
        this.title = title;
    }

    public String getDescription() {
        return description;
    }

    public void setDescription(String description) {
        this.description = description;
    }

    public String getLocation() {
        return location;
    }

    public void setLocation(String location) {
        this.location = location;
    }

    public String getSkills() {
        return skills;
    }

    public void setSkills(String skills) {
        this.skills = skills;
    }

    public String getAvailability() {
        return availability;
    }

    public void setAvailability(String availability) {
        this.availability = availability;
    }

    public String getWorkMode() {
        return workMode;
    }

    public void setWorkMode(String workMode) {
        this.workMode = workMode;
    }

    public String getBannerPath() {
        return bannerPath;
    }

    public void setBannerPath(String bannerPath) {
        this.bannerPath = bannerPath;
    }

    public byte[] getBannerContent() {
        return bannerContent;
    }

    public void setBannerContent(byte[] bannerContent) {
        this.bannerContent = bannerContent;
    }

    public String getBannerContentType() {
        return bannerContentType;
    }

    public void setBannerContentType(String bannerContentType) {
        this.bannerContentType = bannerContentType;
    }

    public Status getStatus() {
        return status;
    }

    public void setStatus(Status status) {
        this.status = status;
    }

    public ApprovalStatus getApprovalStatus() {
        return approvalStatus;
    }

    public void setApprovalStatus(ApprovalStatus approvalStatus) {
        this.approvalStatus = approvalStatus;
    }

    public LocalDateTime getPostedAt() {
        return postedAt;
    }

    public void setPostedAt(LocalDateTime postedAt) {
        this.postedAt = postedAt;
    }

    public LocalDate getDeadline() {
        return deadline;
    }

    public void setDeadline(LocalDate deadline) {
        this.deadline = deadline;
    }

    public Integer getMaxStudents() {
        return maxStudents;
    }

    public void setMaxStudents(Integer maxStudents) {
        this.maxStudents = maxStudents;
    }

    public Integer getTargetStudyYear() {
        return targetStudyYear;
    }

    public void setTargetStudyYear(Integer targetStudyYear) {
        this.targetStudyYear = targetStudyYear;
    }

    public boolean isInFacultyTutoring() {
        return inFacultyTutoring;
    }

    public void setInFacultyTutoring(boolean inFacultyTutoring) {
        this.inFacultyTutoring = inFacultyTutoring;
    }

    public Integer getInternshipWeeks() {
        return internshipWeeks;
    }

    public void setInternshipWeeks(Integer internshipWeeks) {
        this.internshipWeeks = internshipWeeks;
    }

    public List<Application> getApplications() {
        return applications;
    }

    public void setApplications(List<Application> applications) {
        this.applications = applications;
    }
}
