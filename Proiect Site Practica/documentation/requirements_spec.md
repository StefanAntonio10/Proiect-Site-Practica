# Requirements Specification - Internship Portal (Option 2)

## Scope
Platform for managing internship lifecycle between students, companies and department representatives.

## Actors
- Student
- Company Representative
- Department Representative (Admin)

## Functional Requirements
| ID | Requirement | Acceptance Criteria |
|---|---|---|
| FR-01 | The system shall require authentication for all protected features. | Unauthenticated access to protected URLs redirects to `Login`. |
| FR-02 | The system shall enforce role-based access control. | Student cannot access admin/company endpoints; admin-only actions are blocked for non-admin users. |
| FR-03 | A company account shall require admin moderation (approve/reject). | Newly registered company has `PENDING` status; admin can approve/reject; rejected company cannot log in. |
| FR-04 | Company job posts shall require admin moderation. | Newly created/edited company job has `PENDING` approval and is hidden from student listings until approved. |
| FR-05 | The system shall store application status for each student-job pair. | Status values visible and editable by company (`APPLIED`, `IN_REVIEW`, `INTERVIEW`, `OFFERED`, `ACCEPTED`, `REJECTED`). |
| FR-06 | The system shall store interview summary per application. | Company can save and later view interview summary text for each application. |
| FR-07 | The system shall store interview result per application. | Company can save and student/admin can view interview result string. |
| FR-08 | The system shall store final internship grade per application. | Company/admin can set final grade; student/admin can view it. |
| FR-09 | If a student is accepted for one position, other applications for that student are auto-rejected. | Changing one application to `ACCEPTED` changes all others for same student to `REJECTED`. |
| FR-10 | A position shall support multiple students (capacity). | Job has `maxStudents`; when accepted count reaches capacity, position closes automatically. |
| FR-11 | Students shall not be able to apply after a job deadline. | Apply action returns error after job deadline. |
| FR-12 | Admin shall be able to set global application deadline. | Global deadline configurable from admin dashboard and enforced by apply flow. |
| FR-13 | Students shall have a paginated and searchable listing of positions. | Listings support text search and pagination with next/prev navigation. |
| FR-14 | Students shall be able to see detailed job page. | `JobDetails` page displays full metadata and seat information. |
| FR-15 | Students shall be able to upload profile image and CV. | Existing student profile flow supports photo/CV upload and retrieval. |
| FR-16 | Admin shall import students from Excel. | Uploading Excel creates missing students and updates department data. |
| FR-17 | Admin shall import grades from Excel. | Uploading Excel updates department grade/study year and internship final grade. |
| FR-18 | Admin shall export internship grades. | `ExportGrades` downloads CSV with student/company/position/grade data. |
| FR-19 | Admin shall create in-faculty tutoring positions. | Admin form creates `inFacultyTutoring=true` positions. |
| FR-20 | Admin shall view paginated students without accepted internship and assign tutoring positions. | Admin table lists unassigned students and assignment action creates accepted tutoring application. |
| FR-21 | Admin shall see count of approved positions by study year. | Dashboard shows grouped counts by target study year. |
| FR-22 | Students shall see interview results and final grades. | Student dashboard and listings display saved interview/final grade data. |
| FR-23 | Company profiles and job listings shall support moderation and lifecycle visibility. | Approved-only visibility in public listing and status badges in company/admin dashboards. |
| FR-24 | Domain whitelist for company registration shall be manageable by admin. | Admin can add/delete allowed domains. |
| FR-25 | CV and profile image access shall be restricted to authenticated and authorized users. | Endpoints reject unauthorized requests with 403/login redirect. |

## Non-Functional Requirements
- NFR-01: Business logic methods are covered by automated unit tests (`ApplicationPolicyTest`).
- NFR-02: Input handling uses defensive parsing and fallback behavior to reduce runtime failures.
- NFR-03: UI must work on desktop and mobile with Bootstrap responsive layout.

## Traceability Note
Each FR above is mapped to implemented servlets/entities/JSPs in this repository revision.
