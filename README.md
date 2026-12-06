# Campus Issue Tracker (IPT)

Web platform built with Ruby on Rails 8 and PostgreSQL for reporting, mapping, triaging, and resolving campus maintenance, IT, cleaning, security, and safety incidents across the Instituto Politécnico de Tomar (IPT) campus.

## Key Features

- **Institutional Authentication & Role-Based Access Control (RBAC)**:
  - Email/password login via Devise plus institutional Single Sign-On via Microsoft Entra ID OAuth2 (`@ipt.pt` domain restriction).
  - Four application roles (`member`, `maintenance`, `dispatcher`, `admin`) enforced through Pundit policies and policy scopes.
- **Public Transparency & Community Prioritization**:
  - Public dashboard, searchable issue list, interactive campus map (Leaflet + Stimulus), and upvote toggle for authenticated users to surface high-impact campus problems.
  - Sensitive incidents can be marked `public_visibility: false` so only the reporter and campus staff can view them.
- **Maintenance Triage, Work Notes & Photo Evidence**:
  - Dedicated triage board for dispatchers and technicians to assign staff, schedule repairs (`scheduled_for`), update lifecycle status (`open`, `in_progress`, `resolved`, `closed`), and post internal staff-only work notes alongside public comments.
  - Multi-photo upload via Active Storage (PNG, JPEG, WebP up to 5 MB each, maximum 5 photos per issue).
- **Full-Text & Fuzzy Campus Search**:
  - Powered by PostgreSQL `pg_search` and `pg_trgm` (`word_similarity` + weighted `tsearch` across issue title, location, description, building code/name, and reporter name, backed by GIN indexes, with `ILIKE` fallback for short queries under 3 characters).
- **Analytics, CSV Export & Read-Only REST API (`v1`)**:
  - Management metrics view (open/resolved counts, resolution rate, average resolution time, breakdowns by status, category, priority, building, and technician) with CSV export (formula-injection protected).
  - Public JSON endpoints at `/api/v1/issues`, `/api/v1/issues/:id`, and `/api/v1/metrics`.

## Technology Stack

- **Runtime**: Ruby `3.4.13`, Rails `8.1.4.1`, Node.js `24.22.3`
- **Database**: PostgreSQL 17 (`postgres:17-alpine` via Docker Compose) with `pg_trgm`
- **Frontend**: Bootstrap 5, Bootstrap Icons, Turbo, Stimulus, Leaflet, esbuild, Sass + Autoprefixer, Propshaft
- **Auth & Authorization**: Devise, OmniAuth Entra ID (`omniauth-entra-id`, `omniauth-rails_csrf_protection`), Pundit
- **Quality & Security**: Minitest, SimpleCov, RuboCop (`rubocop-rails`, `rubocop-minitest`), Brakeman, Bundler Audit, GitHub Actions CI

## Prerequisites

- Docker & Docker Compose (for PostgreSQL 17)
- `mise` (or local Ruby `3.4.13` and Node.js `24.22.3`)

## Local Setup

1. Clone the repository and enter the project directory:
   ```bash
   cd campus-issue-tracker
   ```
2. Copy the environment template and adjust values if needed (Microsoft Entra ID credentials are optional for local password login):
   ```bash
   cp .env.example .env
   ```
3. Start PostgreSQL in Docker:
   ```bash
   docker compose up -d --wait db
   ```
4. Install Ruby and JavaScript dependencies:
   ```bash
   bundle install
   npm install
   ```
5. Create, migrate, and seed the database, then build frontend assets:
   ```bash
   bin/rails db:prepare
   bin/rails db:seed
   npm run build
   npm run build:css
   ```
6. Start the development server (`web`, `js`, and `css` processes):
   ```bash
   bin/dev
   ```
   Open [http://localhost:3000](http://localhost:3000).

## Seeded Demo Accounts

Running `bin/rails db:seed` creates sample campus buildings, 12 realistic issues, comments, upvotes, and six demo accounts (all using password `password123`):

| Role | Email | Capabilities |
| --- | --- | --- |
| Admin | `admin@ipt.pt` | Full platform administration, user role assignment, building catalog management, analytics, triage |
| Dispatcher | `dispatcher@ipt.pt` | Issue triage, technician assignment, scheduling, status transitions, internal notes, analytics |
| Maintenance | `maintenance@ipt.pt` | Triage view, issue status updates, internal work notes, CSV analytics |
| Maintenance | `maintenance2@ipt.pt` | Second technician account for assignment workflows |
| Member | `member@ipt.pt` | Report issues with coordinates/photos, edit own open issues, upvote, public comments |
| Member | `student@ipt.pt` | Additional campus member account |

## Testing & Quality Assurance

Run the full test suite (with SimpleCov coverage report written to `coverage/`):

```bash
RAILS_ENV=test bin/rails db:prepare
bin/rails test
```

Run static code style, security, and dependency vulnerability checks:

```bash
bundle exec rubocop
bundle exec brakeman -q --no-pager
bundle exec bundle-audit check --update
```

Run system browser tests (requires Chrome/Chromium in CI or local environment):

```bash
bin/rails test:system
```

## CI Pipeline

`.github/workflows/ci.yml` runs on pushes and pull requests to `main` and `dev`:

- **`scan` job**: Executes `rubocop`, `brakeman -q --no-pager`, and `bundle-audit check --update`.
- **`test` job**: Spins up `postgres:17-alpine`, builds JS/CSS bundles with `npm`, prepares the test database, runs Minitest (`bin/rails test`), and runs system tests (`bin/rails test:system`) with Chrome.

## Project Documentation

- [Architecture & Data Model](docs/architecture.md)
- [Sprint Plan & User Stories](docs/sprint-plan.md)
