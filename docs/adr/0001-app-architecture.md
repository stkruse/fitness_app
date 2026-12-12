# ADR 0001: App architecture and tech stack

- Status: accepted
- Date: 2026-12-12

## Context

SKai Fit must run on Android and iOS first and on the web later, with one
codebase. Workouts must keep running without a network connection. Paid
requests (for example to an LLM) need a per-user limit enforced on a server.

## Decision

- **Flutter** for all clients, **Supabase** (cloud, EU region) as backend:
  PostgreSQL with row level security, Auth with email and password, and Edge
  Functions for server-side logic such as the AI gateway.
- **Feature-first structure** in `app/lib/features/<feature>/`, each feature
  split into layers:

  | Layer | Contains | May depend on |
  | --- | --- | --- |
  | `presentation` | Screens, widgets | `application`, `domain` |
  | `application` | Use cases, Riverpod notifiers | `domain` |
  | `domain` | Entities, value objects, repository interfaces | nothing app-specific (no Flutter, no Supabase) |
  | `data` | Supabase and local data sources, DTOs, repository implementations | `domain` |

  Shared code lives in `app/lib/core/`, app-wide wiring (router, theme) in
  `app/lib/app/`.
- **Riverpod** (with code generation) for state and dependency injection,
  **go_router** for navigation and deep links, **freezed** and
  **json_serializable** for immutable models, **drift** for the local database
  (added with the workout feature).
- Expected failures are returned as `Result` values with typed `Failure`
  subclasses instead of thrown exceptions.
- The client never holds secrets. It only knows the Supabase URL and the
  publishable key; access is enforced by RLS in the database.

## Consequences

- Business logic is testable without Flutter or a backend.
- Switching the backend later only touches the `data` layers.
- Edge Functions are written in TypeScript (Deno), not Dart.
