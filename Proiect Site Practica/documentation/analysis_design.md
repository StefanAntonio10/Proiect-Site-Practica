# OO Analysis and Design Summary

## Core Use Cases
- UC-01: Student applies to internship
- UC-02: Company evaluates application and sets interview result/grade
- UC-03: Admin moderates company accounts and job posts
- UC-04: Admin assigns tutoring position to unassigned student
- UC-05: Admin imports/exports student and grade data

## Analysis Model (technology agnostic)
### Main Entities
- User (roles + approval status)
- StudentProfile (academic/contact/CV/photo data)
- JobPosting (position metadata, capacity, approval lifecycle, tutoring flag)
- Application (status workflow, interview summary/result, final grade)
- SystemSetting (global application deadline)
- CompanyDomain (registration whitelist)

### Key Business Rules
- One student can apply to many jobs, but can have only one accepted application.
- Job can accept multiple students up to configured capacity.
- Only approved companies and approved jobs are visible to students.
- Tutoring assignment is department-only and closes normal application loop for that student.

## Design Components
- Presentation layer: JSP pages (`admin_dashboard`, `company_dashboard`, `listings`, `applicants`, `student_dashboard`, `job_details`)
- Controller layer: Servlets per use case
- Service layer: EJB beans (`UserBean`, `JobPostingBean`, `ApplicationBean`, `SystemSettingBean`, `WhitelistBean`)
- Persistence layer: JPA entities
- Security layer: `AuthFilter` + endpoint role checks

## Class Responsibilities
- `UserBean`: user lifecycle, company moderation, student profile updates, unassigned student queries
- `JobPostingBean`: job CRUD, moderation, tutoring retrieval, study-year statistics
- `ApplicationBean`: apply, status transitions, acceptance conflict resolution, grading, export source
- `SystemSettingBean`: global deadline management

## State Overview
### Company Account State
`PENDING -> APPROVED` or `PENDING -> REJECTED`

### Job Approval State
`PENDING -> APPROVED` or `PENDING -> REJECTED`

### Application State
`APPLIED -> IN_REVIEW -> INTERVIEW -> OFFERED -> ACCEPTED`
Alternative terminal state: `REJECTED`

## Sequence Sketch (System Sequence Diagram style)
### Student apply
1. Student submits apply request.
2. System validates auth, approval, deadlines, capacity.
3. System persists application as `APPLIED`.
4. System returns success status to listing UI.

### Company accepts candidate
1. Company sends status update to `ACCEPTED`.
2. System marks selected application accepted.
3. System auto-rejects all other applications for same student.
4. System closes job if capacity reached.

### Admin assigns tutoring
1. Admin selects unassigned student and tutoring job.
2. System creates/updates tutoring application as `ACCEPTED` and department-assigned.
3. System rejects other applications for student.
