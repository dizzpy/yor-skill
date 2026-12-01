# Engineering standards for every story

The checklist behind "scalable, robust, secure". The project's own AGENTS.md / CLAUDE.md is the law for its stack (framework, folder names, helpers). This file is the stack-neutral baseline. Where the project is stricter, follow the project.

## Security (OWASP-minded)

- **Authorization on the server, for every action, endpoint and page**: session → role → **ownership**. Queries filter by the owner or role scope. A missing or foreign record returns **not found**, never "forbidden", so its existence does not leak (no IDOR).
- **Input validation at every boundary** (form, action, API handler, query params) with the project's schema library. Reject unknown fields. Trim and normalise (case, whitespace, formats).
- **Separation of duties**: role rules are enforced in the server action, never only by hiding a button.
- **Personal data**: never in logs, URLs, query strings or error messages. Public outputs use a whitelisted shape (DTO).
- **Uploads**: size, extension and content (magic bytes) checked; random stored name; stored outside public folders; served only through an authorized route.
- **Errors**: return a stable shape (e.g. `{ ok: false, error: { code, messageKey } }`). Never send raw exceptions or stack traces to the client. Unexpected errors go to the project logger with a request id.
- **Abuse**: rate-limit anything that sends messages, checks codes (OTP, passwords) or is expensive.
- **No** raw HTML injection, untyped escape hatches (`any`, ignore comments), secrets in client code, or reading env vars outside the project's config module.
- **Audit**: insert-only audit rows for status changes, decisions, logins, assignments, settings changes (who, when, what, reason, IP) when the project has an audit log.

## Robustness

- **Transactions** for multi-step writes, with the **status check inside** the transaction (e.g. `update … where id = ? and status = 'DRAFT'`, then check the affected count). A double click or retry becomes a no-op (idempotent).
- **Concurrency**: sequence numbers and references come from a DB sequence or a locked counter, never `max()+1`. Uniqueness = code check + unique index; map the DB's unique-violation error to a stable error code.
- **State machines**: transitions defined in one place; exhaustive switch with a compile-time "never" check.
- **Time**: store UTC; compute business dates in the project's time zone. **Money**: decimal types and one formatting helper, never floats.
- **Failure UX**: an error state per route group; forms keep the user's input after an error; submit buttons disabled while pending.

## Data and migrations

- One new, named migration per change. **Never edit a migration that is already merged.**
- Destructive changes (drop, rename, type change, NOT NULL on existing rows) need a safe path: add → backfill → switch → remove later. Flag them in the plan.
- An index for every new filter and sort column. Partial unique indexes for "unique when active"-style rules.
- Seeds are safe to run twice.

## Scalability and performance

- Select only the fields you need; no N+1 (join/include or one batched query); paginate every list (sensible default, hard max).
- Server-side rendering / server components by default where the framework has them; keep client code small; lazy-load heavy parts; optimised images.
- Invalidate caches after writes instead of turning caching off. Never cache per-user or security-sensitive responses publicly.

## Maintainability

- Business logic in domain modules; pages and handlers only call queries and actions.
- Small, single-purpose functions; files under about 300 lines; named exports; the project's import alias.
- Constants and settings in one place; no magic numbers.
- Doc comments on exported module functions; comments say **why**. TODOs reference an issue: `TODO(#123)`.
- Pure rules are unit tested; each user flow has e2e for the happy path, failure paths and role restrictions.

## Accessibility and i18n

- Labels linked to inputs; invalid fields announced (`aria-invalid` + `aria-describedby`); current nav item marked; icon-only buttons have an accessible name; visible focus; logical tab order.
- Tap targets about 44px on mobile; no horizontal scroll at the smallest viewport.
- Every user-facing string comes from the message files, and every locale gets the same keys in the same change. No fixed heights on text; test the longest locale.
