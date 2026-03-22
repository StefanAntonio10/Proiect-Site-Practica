# PracticePal - Internship Management Platform

## Overview
PracticePal is a Jakarta EE web application that manages the internship lifecycle between students, companies and department representatives.

## Implemented Capabilities
- Authentication and role-based authorization (`ADMIN`, `STUDENT`, `COMPANY`)
- Company account moderation (approve/reject)
- Job posting moderation (approve/reject)
- Student internship listings with search/filter/pagination and detailed view
- Student applications with company-side status updates
- Interview summary/result and final grade tracking per application
- Auto-rejection of other applications after one acceptance
- Job capacity support (multiple students per position)
- Global application deadline configurable by admin
- Excel import for students and grades
- CSV export for internship grading report
- In-faculty tutoring positions and assignment for unplaced students

## Project Structure
- `src/main/java` - servlets, EJBs, entities, filters
- `src/main/webapp` - JSP views and static assets
- `documentation` - requirements, planning, analysis/design, validation test specification
- `src/test/java` - automated unit tests

## Documentation
- `documentation/requirements_spec.md`
- `documentation/project_plan.md`
- `documentation/analysis_design.md`
- `documentation/test_specification.md`

## Notes
Gradle wrapper downloads are required for running tests/build via `./gradlew.bat` if not already cached locally.
