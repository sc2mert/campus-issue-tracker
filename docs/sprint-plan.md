# Sprint Plan & Backlog

This document captures the three-sprint delivery plan used to build Campus Issue Tracker, aligned with Git feature branches, Pull Requests into `dev`, and the `v1.0.0` release on `main`.

## Definition of Done (DoD)

A User Story or Task is considered complete when:

1. Implementation passes all Minitest unit, policy, and integration tests (`bin/rails test`) with at least 80% SimpleCov line coverage.
2. Static analysis (`bundle exec rubocop`), security scanning (`bundle exec brakeman`), and dependency auditing (`bundle exec bundle-audit check --update`) report zero issues.
3. JS and CSS bundles compile cleanly via `npm run build` and `npm run build:css`.
4. All code, templates, tests, documentation, and commit messages are written in English and reviewed via Pull Request before merging into `dev`.

---

## Sprint 1 — Foundation, Authentication & Role-Based Access Control

**Branch**: `feature/task-1-auth-and-authorization`

### User Stories & Tasks

- **US-01: Institutional Campus Sign-In**
  - *Story*: As an IPT student or staff member, I want to register or sign in using my `@ipt.pt` email or Microsoft Entra ID account so that only campus community members can submit and manage reports.
  - *Acceptance Criteria*:
    - Users can sign up/sign in via Devise email & password or Entra ID callback.
    - Non-`@ipt.pt` institutional SSO callbacks are rejected with an alert and redirect to login.
    - Every account defaults to the `member` role.
  - *Tasks*: Configure Devise User model & views, add `Users::OmniauthCallbacksController`, enforce `@ipt.pt` domain check, add `provider`/`uid` uniqueness index.

- **US-02: Role-Based Authorization Policies**
  - *Story*: As a system administrator, I want every controller action governed by explicit role policies so that students, technicians, dispatchers, and admins only access permitted operations.
  - *Acceptance Criteria*:
    - ApplicationController enforces Pundit authorization (`verify_authorized` / `verify_policy_scoped`) on every non-Devise controller action.
    - Four roles (`member`, `maintenance`, `dispatcher`, `admin`) have distinct permissions across issues, comments, upvotes, analytics, users, and buildings.
  - *Tasks*: Define domain schema (`buildings`, `issues`, `comments`, `issue_upvotes`, Active Storage), implement Pundit policies and scopes, enable PostgreSQL `pg_trgm` + GIN search indexes.

---

## Sprint 2 — Core Issue Lifecycle, Map Visualization & Analytics

**Branch**: `feature/task-2-controllers-api-and-ui`

### User Stories & Tasks

- **US-03: Report, Search & Upvote Campus Issues**
  - *Story*: As a campus member, I want to report issues with a building, location, coordinates, and optional photos, search existing reports, and upvote urgent issues so facilities teams see what matters most.
  - *Acceptance Criteria*:
    - Submitting an issue validates required fields and attaches up to 5 PNG/JPEG/WebP photos (max 5 MB each).
    - Full-text and typo-tolerant (`pg_trgm`) search filters across title, description, location, building, and reporter alongside status, category, building, priority, and sort filters.
    - Authenticated users can toggle one upvote per issue, updating `upvotes_count` atomically.
  - *Tasks*: Implement `IssuesController`, `UpvotesController`, `DashboardController`, weighted `pg_search_scope`, Stimulus Leaflet `map_controller.js`, and Bootstrap 5 views.

- **US-04: Maintenance Triage, Work Notes & Administration**
  - *Story*: As a dispatcher or technician, I want a triage queue to assign technicians, update status, schedule repair dates, and leave internal work notes without exposing internal details to the public.
  - *Acceptance Criteria*:
    - Dispatchers can assign any staff member and set `scheduled_for`; technicians and dispatchers can change status and post internal comments hidden from non-staff.
    - Staff can view KPI analytics and export sanitized CSV reports; admins can manage building coordinates and user roles (preventing removal of the last admin).
  - *Tasks*: Implement `CommentsController`, `AnalyticsController` + CSV export, `Admin::UsersController`, `Admin::BuildingsController`, `Api::V1` JSON controllers, and idempotent `db/seeds.rb`.

---

## Sprint 3 — Automated Testing, Security Hardening & Documentation

**Branch**: `feature/task-3-tests-qa-and-docs`

### User Stories & Tasks

- **US-05: Automated Test Suite, QA Gates & Documentation**
  - *Story*: As a project maintainer, I want comprehensive automated tests, static security scans, and clear documentation so every commit can be verified automatically in CI and onboarded quickly by evaluators.
  - *Acceptance Criteria*:
    - Model, Pundit policy, controller/integration, OmniAuth, API v1, and system tests pass with >= 80% SimpleCov line coverage.
    - RuboCop, Brakeman, and Bundler Audit pass with zero errors/warnings/vulnerabilities.
    - `README.md`, `docs/architecture.md`, and `docs/sprint-plan.md` document setup, schema, RBAC, API, and sprint delivery.
  - *Tasks*: Write Minitest suite & fixtures, configure SimpleCov threshold, resolve `oauth2` advisory and Brakeman/RuboCop findings, verify HTTP smoke checks against local Puma, author documentation, and tag `v1.0.0` on `main`.
