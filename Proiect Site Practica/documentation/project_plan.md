# Project Plan - Internship Portal

## Work Packages
| WP | Description | Dependencies |
|---|---|---|
| WP1 | Setup repository and baseline architecture | - |
| WP2 | Requirements analysis and refinement | WP1 |
| WP3 | Domain model and persistence design | WP2 |
| WP4 | Authentication and authorization | WP3 |
| WP5 | Student flows (profile, listing, apply) | WP4 |
| WP6 | Company flows (post, applicants, interview, grading) | WP4, WP5 |
| WP7 | Admin flows (moderation, import/export, tutoring assignment) | WP4, WP6 |
| WP8 | Validation and automated tests | WP5, WP6, WP7 |
| WP9 | Documentation and final review | WP8 |

## Milestone Timeline (example)
- M1: Requirements freeze
- M2: Core data model + auth complete
- M3: Student/company end-to-end complete
- M4: Admin governance complete
- M5: Test and documentation complete

## Resource Planning
- Team Member A: Authentication, security filter, session handling
- Team Member B: Student and listing flows, pagination, UX
- Team Member C: Company posting/interview/evaluation flows
- Team Member D: Admin moderation/import-export/tutoring assignment and QA

## Configuration Management
- Git repository: `software-engineering-project-team_17`
- Branching model: `main` + feature branches (`feature/*`)
- Pull requests required for all feature integration
- Code review checklist:
  - Functional correctness
  - Access control and validation
  - Regression risk
  - Test coverage for new logic

## Quality Gates
- Build succeeds
- Unit tests succeed
- Manual sanity tests for each actor role
- Requirements-to-test traceability updated
