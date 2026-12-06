# System Architecture

## Overview

Campus Issue Tracker follows a standard monolithic Rails 8 MVC architecture backed by PostgreSQL 17, using Hotwire (Turbo + Stimulus) and Bootstrap 5 for server-rendered views, Leaflet for geospatial campus mapping, Active Storage for uploaded evidence photos, Devise + OmniAuth Entra ID for authentication, and Pundit for fine-grained authorization.

## Database Schema & Entity Relationships

```mermaid
erDiagram
    USERS ||--o{ ISSUES : reports
    USERS ||--o{ ISSUES : assigned_to
    USERS ||--o{ COMMENTS : writes
    USERS ||--o{ ISSUE_UPVOTES : casts
    BUILDINGS ||--o{ ISSUES : contains
    ISSUES ||--o{ COMMENTS : has
    ISSUES ||--o{ ISSUE_UPVOTES : receives
    ISSUES ||--o{ ACTIVE_STORAGE_ATTACHMENTS : photos

    USERS {
        bigint id PK
        string email UK
        string name
        string department
        integer role
        string provider
        string uid
        integer sign_in_count
        datetime created_at
    }

    BUILDINGS {
        bigint id PK
        string code UK
        string name
        text description
        decimal latitude
        decimal longitude
    }

    ISSUES {
        bigint id PK
        string title
        text description
        string location
        string status
        string priority
        string category
        decimal latitude
        decimal longitude
        boolean public_visibility
        integer upvotes_count
        date scheduled_for
        datetime resolved_at
        bigint building_id FK
        bigint reporter_id FK
        bigint assignee_id FK
        datetime created_at
    }

    COMMENTS {
        bigint id PK
        bigint issue_id FK
        bigint user_id FK
        text body
        boolean internal
        datetime created_at
    }

    ISSUE_UPVOTES {
        bigint id PK
        bigint issue_id FK
        bigint user_id FK
        datetime created_at
    }
```

### Schema Highlights

- **Unique Constraints & Counter Caches**:
  - `users` enforces uniqueness on `email` and `[:provider, :uid]`.
  - `buildings` enforces uniqueness on `code` and `name`.
  - `issue_upvotes` enforces uniqueness on `[:issue_id, :user_id]` and maintains `issues.upvotes_count` via ActiveRecord `counter_cache`.
- **Automatic Coordinates & Resolution Timestamps**:
  - When custom coordinates are omitted on issue submission, `Issue#set_default_coordinates` defaults `latitude` and `longitude` to the selected `Building` coordinates.
  - Moving an issue to `resolved` or `closed` automatically populates `resolved_at`; reopening clears `resolved_at`.

## Authentication & Authorization Matrix

Authentication is handled by Devise (`database_authenticatable`, `registerable`, `recoverable`, `rememberable`, `validatable`, `trackable`, `omniauthable`). Institutional Microsoft Entra ID callbacks verify that the authenticated account ends with `@ipt.pt`.

Authorization is enforced on every controller action via a unified `verify_pundit_authorization` callback in `ApplicationController`:

| Capability | Guest | Member | Maintenance | Dispatcher | Admin |
| --- | --- | --- | --- | --- | --- |
| View public issues, dashboard & map | Yes | Yes | Yes | Yes | Yes |
| View non-public (`public_visibility: false`) issues | No | Own only | Yes | Yes | Yes |
| Read public REST API (`/api/v1/*`) | Yes | Yes | Yes | Yes | Yes |
| Report a new issue & attach photos | No | Yes | Yes | Yes | Yes |
| Edit own open issue | No | Yes | Yes | Yes | Yes |
| Upvote & post public comments | No | Yes | Yes | Yes | Yes |
| Triage queue, update status, post internal notes | No | No | Yes | Yes | Yes |
| Assign technician & schedule intervention (`scheduled_for`) | No | No | No | Yes | Yes |
| Analytics dashboard & CSV export | No | No | Yes | Yes | Yes |
| Manage buildings & user roles (`/admin/*`) | No | No | No | No | Yes |
| Delete any issue or comment | No | No | No | No | Yes |

## Search & Indexing Design

`Issue.search_text(query)` adapts to query length:

- **Queries of 3+ characters** run `pg_search_scope :search_full_text`:
  - Weighted `tsearch` (`prefix: true`, `dictionary: "english"`, `any_word: true`) across `title` (`A`), `location` (`A`), `description` (`B`), plus associated `building` (`name`, `code`) and `reporter` (`name`).
  - Fuzzy `trigram` matching (`word_similarity: true`, `threshold: 0.3`) backed by the PostgreSQL `pg_trgm` extension.
- **Queries under 3 characters** fall back to parameterized `ILIKE` matching on `title`, `location`, and `description` with `sanitize_sql_like`.
- **PostgreSQL GIN Indexes**: Migration `AddIssueSearchIndexes` enables `pg_trgm` and adds:
  - `issues_search_idx`: GIN `to_tsvector('english', ...)` index over `title`, `location`, and `description`.
  - `issues_title_trgm_idx`: GIN `gin_trgm_ops` index on `issues.title`.

## JSON API (`v1`)

All endpoints under `/api/v1` return read-only JSON representations limited to publicly visible issues (`Issue.publicly_visible`):

- **`GET /api/v1/issues`**:
  - Supports query parameters `q`, `status`, `category`, `building_id`, `priority`, `sort`, `page`, and `per_page` (1–100, default 20).
  - Returns `issues` array and `meta` pagination metadata (`current_page`, `total_pages`, `total_count`).
- **`GET /api/v1/issues/:id`**:
  - Returns detailed public attributes for a single visible issue (`description`, `reporter`, `assignee`, `scheduled_for`, `building`, coordinates, timestamps). Returns `404` for restricted issues.
- **`GET /api/v1/metrics`**:
  - Returns aggregated campus metrics (`summary` totals, `resolution_rate_percent`, `average_resolution_hours`, plus `by_status`, `by_category`, and `by_priority` maps).
