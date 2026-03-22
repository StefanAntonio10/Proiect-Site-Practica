package org.example.mypracticepal.ejb;

import jakarta.ejb.Stateless;
import jakarta.inject.Inject;
import jakarta.persistence.EntityManager;
import jakarta.persistence.PersistenceContext;
import org.example.mypracticepal.common.PasswordUtil;
import org.example.mypracticepal.common.UserDto;
import org.example.mypracticepal.common.UserRole;
import org.example.mypracticepal.entities.Application;
import org.example.mypracticepal.entities.StudentProfile;
import org.example.mypracticepal.entities.User;

import java.util.List;
import java.util.Locale;

@Stateless
public class UserBean {

    private static final String ADMIN_EMAIL = "admin@ulbsibiu.ro";

    @PersistenceContext
    private EntityManager entityManager;

    @Inject
    private WhitelistBean whitelistBean;

    public User createUser(UserDto userDto) throws Exception {
        String email = normalizeEmail(userDto.getEmail());
        if (email == null) {
            throw new Exception("Email invalid");
        }
        if (findByEmail(email) != null) {
            throw new Exception("Email already exists");
        }

        UserRole assignedRole;

        if (ADMIN_EMAIL.equals(email)) {
            assignedRole = UserRole.ADMIN;
        } else if (email.endsWith("@ulbsibiu.ro")) {
            assignedRole = UserRole.STUDENT;
        } else if (whitelistBean.isDomainAllowed(email)) {
            assignedRole = UserRole.COMPANY;
        } else {
            throw new Exception("Email-ul nu apartine unui domeniu autorizat!");
        }

        User user = new User();
        user.setFullName(normalizeFullName(userDto.getFullName(), email));
        user.setEmail(email);
        user.setPassword(PasswordUtil.hashPassword(userDto.getPassword()));
        user.setRole(assignedRole);

        if (assignedRole == UserRole.COMPANY) {
            user.setApprovalStatus(User.ApprovalStatus.PENDING);
        } else {
            user.setApprovalStatus(User.ApprovalStatus.APPROVED);
        }

        entityManager.persist(user);
        entityManager.flush();
        return user;
    }

    public User verifyUser(String email, String password) {
        String normalizedEmail = normalizeEmail(email);
        if (normalizedEmail == null || password == null) {
            return null;
        }

        User user = findByEmail(normalizedEmail);
        if (user == null || !PasswordUtil.verifyPassword(password, user.getPassword())) {
            return null;
        }
        if (PasswordUtil.needsRehash(user.getPassword())) {
            user.setPassword(PasswordUtil.hashPassword(password));
            entityManager.merge(user);
        }
        return user;
    }

    public List<User> getAllUsers() {
        return entityManager.createQuery("SELECT u FROM User u ORDER BY u.fullName", User.class)
                .getResultList();
    }

    public List<User> listPendingCompanies() {
        return entityManager.createQuery(
                        "SELECT u FROM User u WHERE u.role = :company AND u.approvalStatus = :pending ORDER BY u.fullName",
                        User.class)
                .setParameter("company", UserRole.COMPANY)
                .setParameter("pending", User.ApprovalStatus.PENDING)
                .getResultList();
    }

    public void moderateCompanyApproval(Long userId, User.ApprovalStatus status) {
        User user = entityManager.find(User.class, userId);
        if (user == null || user.getRole() != UserRole.COMPANY || status == null) {
            return;
        }
        user.setApprovalStatus(status);
        entityManager.merge(user);
    }

    public List<User> listStudentsWithoutAcceptedInternship(String search, int offset, int pageSize) {
        String normalizedSearch = normalizeSearch(search);
        String jpql = "SELECT u FROM User u " +
                "WHERE u.role = :student " +
                "  AND NOT EXISTS (" +
                "    SELECT a.id FROM Application a WHERE a.student.id = u.id AND a.status = :accepted" +
                "  ) ";
        if (normalizedSearch != null) {
            jpql += " AND (LOWER(u.fullName) LIKE :query OR LOWER(u.email) LIKE :query) ";
        }
        jpql += " ORDER BY u.fullName ASC";

        var query = entityManager.createQuery(jpql, User.class)
                .setParameter("student", UserRole.STUDENT)
                .setParameter("accepted", Application.Status.ACCEPTED)
                .setFirstResult(Math.max(0, offset))
                .setMaxResults(Math.max(1, pageSize));
        if (normalizedSearch != null) {
            query.setParameter("query", "%" + normalizedSearch + "%");
        }
        return query.getResultList();
    }

    public long countStudentsWithoutAcceptedInternship(String search) {
        String normalizedSearch = normalizeSearch(search);
        String jpql = "SELECT COUNT(u) FROM User u " +
                "WHERE u.role = :student " +
                "  AND NOT EXISTS (" +
                "    SELECT a.id FROM Application a WHERE a.student.id = u.id AND a.status = :accepted" +
                "  ) ";
        if (normalizedSearch != null) {
            jpql += " AND (LOWER(u.fullName) LIKE :query OR LOWER(u.email) LIKE :query) ";
        }

        var query = entityManager.createQuery(jpql, Long.class)
                .setParameter("student", UserRole.STUDENT)
                .setParameter("accepted", Application.Status.ACCEPTED);
        if (normalizedSearch != null) {
            query.setParameter("query", "%" + normalizedSearch + "%");
        }
        Long count = query.getSingleResult();
        return count == null ? 0L : count;
    }

    public void deleteUser(Long userId) {
        User user = entityManager.find(User.class, userId);
        if (user != null) {
            entityManager.remove(user);
        }
    }

    public User findByEmail(String email) {
        String normalizedEmail = normalizeEmail(email);
        if (normalizedEmail == null) {
            return null;
        }
        List<User> result = entityManager.createQuery("SELECT u FROM User u WHERE u.email = :email", User.class)
                .setParameter("email", normalizedEmail)
                .setMaxResults(1)
                .getResultList();
        return result.isEmpty() ? null : result.get(0);
    }

    public User findById(Long id) {
        return entityManager.find(User.class, id);
    }

    public void updateDepartmentStudentData(String email, Integer studyYear, String departmentGrade) {
        User user = findByEmail(email);
        if (user == null || user.getRole() != UserRole.STUDENT) {
            return;
        }

        StudentProfile profile = entityManager.find(StudentProfile.class, user.getId());
        if (profile == null) {
            profile = new StudentProfile(user);
        }

        if (studyYear != null && studyYear >= 1 && studyYear <= 6) {
            profile.setStudyYear(studyYear);
        }
        if (departmentGrade != null && !departmentGrade.isBlank()) {
            profile.setDepartmentGrade(departmentGrade.trim());
        }

        entityManager.merge(profile);
    }

    public void updateStudentProfile(
            String email,
            String bio,
            String skills,
            String displayName,
            Integer age,
            String city,
            String country,
            String faculty,
            String specialization,
            String studyCycle,
            Integer studyYear,
            String availability,
            String workMode,
            String facultyEmail,
            String personalEmail,
            String phone,
            String externalLinkType,
            String externalLinkUrl,
            String fileName,
            byte[] cvData,
            String profilePhotoName,
            String profilePhotoType,
            byte[] profilePhotoData
    ) {
        User user = findByEmail(email);
        if (user != null && user.getRole() == UserRole.STUDENT) {
            StudentProfile profile = entityManager.find(StudentProfile.class, user.getId());
            if (profile == null) {
                profile = new StudentProfile(user);
            }
            profile.setBio(bio);
            profile.setSkills(skills);
            profile.setDisplayName(displayName);
            profile.setAge(age);
            profile.setCity(city);
            profile.setCountry(country);
            profile.setFaculty(faculty);
            profile.setSpecialization(specialization);
            profile.setStudyCycle(studyCycle);
            if (studyYear != null) {
                profile.setStudyYear(studyYear);
            }
            profile.setAvailability(availability);
            profile.setWorkMode(workMode);
            profile.setFacultyEmail(facultyEmail);
            profile.setPersonalEmail(personalEmail);
            profile.setPhone(phone);
            profile.setExternalLinkType(externalLinkType);
            profile.setExternalLinkUrl(externalLinkUrl);

            if (cvData != null) {
                profile.setCvPath(fileName);
                profile.setCvContent(cvData);
            }
            if (profilePhotoData != null) {
                profile.setProfilePhotoName(profilePhotoName);
                profile.setProfilePhotoType(profilePhotoType);
                profile.setProfilePhotoContent(profilePhotoData);
            }
            entityManager.merge(profile);
        }
    }

    public StudentProfile getProfileById(Long id) {
        return entityManager.find(StudentProfile.class, id);
    }

    public StudentProfile getStudentProfileByEmail(String email) {
        User user = findByEmail(email);
        if (user != null) {
            return entityManager.find(StudentProfile.class, user.getId());
        }
        return null;
    }

    private String normalizeSearch(String value) {
        if (value == null) {
            return null;
        }
        String trimmed = value.trim().toLowerCase();
        return trimmed.isEmpty() ? null : trimmed;
    }

    private String normalizeEmail(String email) {
        if (email == null) {
            return null;
        }
        String normalized = email.trim().toLowerCase(Locale.ROOT);
        return normalized.isEmpty() ? null : normalized;
    }

    private String normalizeFullName(String fullName, String fallbackEmail) {
        if (fullName == null) {
            return fallbackEmail;
        }
        String normalized = fullName.trim();
        return normalized.isEmpty() ? fallbackEmail : normalized;
    }
}
