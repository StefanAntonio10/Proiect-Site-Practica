package org.example.mypracticepal.entities;

import jakarta.persistence.*;

@Entity
@Table(name = "student_profiles")
public class StudentProfile {

    @Id
    private Long id;

    @OneToOne
    @MapsId
    @JoinColumn(name = "user_id")
    private User user;

    @Lob
    @Column(columnDefinition = "LONGTEXT")
    private String bio;

    private String skills;

    @Column(name = "display_name")
    private String displayName;

    private Integer age;

    private String city;

    private String country;

    private String faculty;

    private String specialization;

    @Column(name = "study_cycle")
    private String studyCycle;

    @Column(name = "study_year")
    private Integer studyYear;

    private String availability;

    @Column(name = "work_mode")
    private String workMode;

    @Column(name = "faculty_email")
    private String facultyEmail;

    @Column(name = "personal_email")
    private String personalEmail;

    private String phone;

    @Column(name = "external_link_type")
    private String externalLinkType;

    @Column(name = "external_link_url", length = 500)
    private String externalLinkUrl;

    @Column(name = "profile_photo_name")
    private String profilePhotoName;

    @Column(name = "profile_photo_type")
    private String profilePhotoType;

    @Lob
    @Column(name = "profile_photo_content", columnDefinition = "LONGBLOB")
    private byte[] profilePhotoContent;

    @Column(name = "cv_path")
    private String cvPath;

    @Lob
    @Column(name = "cv_content", columnDefinition = "LONGBLOB")
    private byte[] cvContent;

    @Column(name = "department_grade", length = 32)
    private String departmentGrade;

    public StudentProfile() {
    }

    public StudentProfile(User user) {
        this.user = user;
    }

    public String getCvPath() {
        return cvPath;
    }

    public void setCvPath(String cvPath) {
        this.cvPath = cvPath;
    }

    public byte[] getCvContent() {
        return cvContent;
    }

    public void setCvContent(byte[] cvContent) {
        this.cvContent = cvContent;
    }

    public String getDepartmentGrade() {
        return departmentGrade;
    }

    public void setDepartmentGrade(String departmentGrade) {
        this.departmentGrade = departmentGrade;
    }

    public String getDisplayName() {
        return displayName;
    }

    public void setDisplayName(String displayName) {
        this.displayName = displayName;
    }

    public Integer getAge() {
        return age;
    }

    public void setAge(Integer age) {
        this.age = age;
    }

    public String getCity() {
        return city;
    }

    public void setCity(String city) {
        this.city = city;
    }

    public String getCountry() {
        return country;
    }

    public void setCountry(String country) {
        this.country = country;
    }

    public String getFaculty() {
        return faculty;
    }

    public void setFaculty(String faculty) {
        this.faculty = faculty;
    }

    public String getSpecialization() {
        return specialization;
    }

    public void setSpecialization(String specialization) {
        this.specialization = specialization;
    }

    public String getStudyCycle() {
        return studyCycle;
    }

    public void setStudyCycle(String studyCycle) {
        this.studyCycle = studyCycle;
    }

    public Integer getStudyYear() {
        return studyYear;
    }

    public void setStudyYear(Integer studyYear) {
        this.studyYear = studyYear;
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

    public String getFacultyEmail() {
        return facultyEmail;
    }

    public void setFacultyEmail(String facultyEmail) {
        this.facultyEmail = facultyEmail;
    }

    public String getPersonalEmail() {
        return personalEmail;
    }

    public void setPersonalEmail(String personalEmail) {
        this.personalEmail = personalEmail;
    }

    public String getPhone() {
        return phone;
    }

    public void setPhone(String phone) {
        this.phone = phone;
    }

    public String getExternalLinkType() {
        return externalLinkType;
    }

    public void setExternalLinkType(String externalLinkType) {
        this.externalLinkType = externalLinkType;
    }

    public String getExternalLinkUrl() {
        return externalLinkUrl;
    }

    public void setExternalLinkUrl(String externalLinkUrl) {
        this.externalLinkUrl = externalLinkUrl;
    }

    public String getProfilePhotoName() {
        return profilePhotoName;
    }

    public void setProfilePhotoName(String profilePhotoName) {
        this.profilePhotoName = profilePhotoName;
    }

    public String getProfilePhotoType() {
        return profilePhotoType;
    }

    public void setProfilePhotoType(String profilePhotoType) {
        this.profilePhotoType = profilePhotoType;
    }

    public byte[] getProfilePhotoContent() {
        return profilePhotoContent;
    }

    public void setProfilePhotoContent(byte[] profilePhotoContent) {
        this.profilePhotoContent = profilePhotoContent;
    }

    public String getBio() {
        return bio;
    }

    public void setBio(String bio) {
        this.bio = bio;
    }

    public String getSkills() {
        return skills;
    }

    public void setSkills(String skills) {
        this.skills = skills;
    }

    public Long getId() {
        return id;
    }

    public void setId(Long id) {
        this.id = id;
    }

    public User getUser() {
        return user;
    }

    public void setUser(User user) {
        this.user = user;
    }
}
