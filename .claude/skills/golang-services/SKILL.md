---
name: golang-services
description: |
  Build and manage Go backends with Echo + PostgreSQL + sqlc.
  Use this skill whenever the user needs to:
  - Scaffold new API features (handlers, services, repositories, DTOs)
  - Implement REST endpoints following the project's API spec
  - Write or modify database queries (sqlc) and migrations
  - Add middleware (auth, logging, CORS, rate limiting)
  - Configure dependency injection (Wire)
  - Write integration or unit tests for the backend
  - Debug or refactor existing Go service code
  - Set up Docker, CI, or deployment configuration

  Trigger for any request involving Go backend development, API implementation,
  database migrations, SQL queries, authentication/authorization logic,
  or backend infrastructure.
---

# Go Backend — Echo + PostgreSQL + sqlc

## Overview

> This skill covers the full backend stack: project scaffolding, feature development, database management, auth, testing, and deployment.
> Before implementing, read the project's CLAUDE.md and any API/schema docs to understand project-specific conventions.

### Architecture — source of truth

**`docs/architecture/backend-tech-decisions.md` (the ADR) is authoritative** for the project's architecture: package/layer layout, per-layer responsibilities, dependency direction, DI wiring, and testing strategy. Read it before making any structural decision.

This skill only carries stack conventions that are independent of layout (errors, sqlc, migrations, logging, security, codegen commands). Where any structural guidance or template in this skill differs from the ADR, **the ADR wins** — follow it, and do not copy the ADR's layout into this skill.

## Goal

## Required reading (before any draft / decision)

Before implementing any feature or making changes, read the relevant subset:

| What | When to read |
|------|-------------|
| `docs/architecture/backend-tech-decisions.md` | **Before any structural decision** — authoritative for package/layer layout, per-layer responsibilities, dependency direction, DI, and testing strategy |
| `docs/00_overview.md` | First time working on the project |
| `docs/backend/<feature>/` | Before implementing that feature's API endpoints |
| `docs/backend/api.md` | For the full API endpoint index |
| `docs/database/schema.md` | When understanding data shape for queries/models |
| `golang-services/internal/server/router.go` | Before adding/modifying route registrations |
| `golang-services/cmd/server/wire.go` | Before adding/modifying DI wiring |
| `golang-services/sqlc.yaml` + existing queries | Before writing new SQL queries |
| The existing feature code (in the layers the ADR defines) | Before modifying an existing feature |

## Checklist

Step-by-step workflow for adding a new feature:

1. **Read design docs** — `docs/backend/<feature>/` for API spec, request/response shapes, business rules.
2. **Migration** — Create `up.sql` and `down.sql` in `internal/platform/database/migrations/` via `make migrate-create name=<name>`.
3. **SQL queries** — Write named queries in `internal/platform/sqlc/queries/<feature>.sql`, then `make sqlc` to generate Go code.
4. **DTOs** — Define request/response structs with `json` and `validate` tags, in the layer the ADR designates for DTOs.
5. **Domain / Repository / Service** — Implement business logic and data access across the layers the ADR defines (including any repository/domain layers and the interfaces between them). Follow the ADR's dependency direction; use `*database.TxManager` for multi-table writes; return `*apperror.AppError` for all expected errors.
6. **Handler** — Write thin HTTP handler (bind, validate, call service, respond) in the transport layer per the ADR. Add Swagger godoc annotations.
7. **Convert helpers** — Add type-mapping helpers that convert between layers as the ADR prescribes; never expose sqlc models in responses.
8. **Wire DI** — Add constructor calls in `cmd/server/wire.go`, then `make wire` to regenerate `wire_gen.go`.
9. **Register routes** — Add route group and endpoints in `internal/server/router.go`. Pass handler + middleware.
10. **Swagger** — Run `make swagger` to regenerate API docs.
11. **Test** — Write tests per the ADR's testing strategy. Run `make test`.
12. **Verify** — `go vet ./...` and `make lint` must be clean.

## Context (dynamic)

## Approach

> Run the phases in order. A → B are silent (no code yet); C onward produce/verify code.
> Treat the brainstorm/spec agreed in Phase A as the source of truth that Phase E checks against.

### Phase A — Resolve brainstorm (silent + confirm)

- Read the relevant `docs/backend/<feature>/` spec plus any rows in **Required reading** that the task touches.
- Restate the goal in your own words: endpoints, request/response shapes, business rules, auth requirements, and which tables are affected.
- Surface assumptions and open questions. If multiple interpretations exist, present them — don't pick silently.
- **Confirm with the user** before writing code when the API spec is ambiguous, missing, or contradicts existing code or the DB schema. Otherwise proceed with the stated assumptions.

### Phase B — Codebase recon (silent)

- Inspect the closest analogous feature for patterns to mirror, following the layer/package split the ADR defines.
- Read the wiring touchpoints: `internal/server/router.go`, `cmd/server/wire.go`, `sqlc.yaml` + existing queries, and relevant migrations.
- Identify reusable assets: `apperror` sentinels, `database.TxManager`, `authctx`, validation tags, and existing convert helpers.
- Map exactly which files you will create vs. modify. Keep the change surface minimal.

### Phase C — Implementation

- Follow the **Checklist** steps 1 → 11 in dependency order: migration → SQL/sqlc → DTOs → service → handler → convert → wire → routes → swagger → tests.
- Keep the dependency direction defined in the ADR strict. No reverse imports.
- Services return `*apperror.AppError` for all expected errors; handlers stay thin (bind, validate, call, respond).
- Never expose sqlc models in responses — map through `convert.go`. Use `decimal.Decimal` for money, `uuid.UUID` for IDs.

### Phase D — Compile & Build

- Regenerate code whenever its source changed: `make sqlc` (queries), `make wire` (DI), `make swagger` (docs).
- Build the server / run `go build ./...` to confirm everything compiles.
- Resolve all compile and codegen errors before moving on.

### Phase E — Đối chiếu code vs brainstorm (compliance + fix loop) ⭐

- Compare the implemented code against the Phase A spec, item by item: every endpoint, request/response field, validation rule, business rule, and error case.
- For each gap or deviation, fix it and re-run Phase D. **Loop** until code fully matches the agreed spec and the API contract in `docs/backend/<feature>/`.
- If a deviation is intentional (spec was wrong or impractical), note it for Phase G instead of silently diverging.

### Phase F — Verify and Self review

- `go vet ./...` and `make lint` (`golangci-lint run ./...`) must be clean; `make test` passes.
- Walk the **Pre-Finish Checklist** and confirm every box.
- Self-review against **Conventions & Prohibitions**: no `fmt.Println`/`log.Println`, no raw DB errors to client, no `panic`, no hardcoded secrets, no `*` in SELECT, every `up.sql` has a `down.sql`.

### Phase G — Report & Raise QA Clarification

- Summarize what changed: migrations, queries, DTOs, service/handler, routes, wire entries, swagger.
- List anything skipped, deferred, or deviating from the spec (from Phase E) with the reason.
- Raise QA clarification questions for any spec ambiguity discovered during implementation that the user still needs to decide.

## Conventions & Prohibitions

### Do

- Return `*AppError` from service methods for all expected errors.
- Use `context.Context` as the first parameter of every service and query method.
- Use `uuid.UUID` for all entity IDs.
- Use `decimal.Decimal` (shopspring) for all monetary amounts.
- Use `time.Time` with timezone for all timestamps; serialize as ISO-8601 with offset.
- Keep handlers thin: bind, validate, call service, respond.
- Use `zerolog.Ctx(ctx)` for structured logging.
- Name SQL query files by domain, not by table.
- Write at least service-level unit tests for every feature.
- Use database transactions (`TxManager.WithTx`) for operations that modify multiple tables.
- Validate at the HTTP boundary (handler); trust data inside the service layer.
- Use Go's standard `errors.Is` / `errors.As` for error checking.
- Follow the project's API contract exactly when one exists.
- Add Swagger godoc annotations to every handler.
- Use `authctx.GetUserID(c)` to get the authenticated user ID in handlers.
- Use `apperror.ErrInternal.Wrap(err)` for unexpected database/infrastructure errors.
- Clone sentinels with `.WithMessage()` / `.WithFields()` — never mutate the original.

### Do NOT

- **Never** use `fmt.Println` or `log.Println` — use zerolog.
- **Never** store passwords or tokens in plain text — always hash (argon2id for passwords, SHA-256 for tokens).
- **Never** return raw database errors to the client — wrap in `AppError`.
- **Never** put business logic in handlers — handlers are HTTP glue only.
- **Never** use `panic` for error handling — return errors.
- **Never** hardcode secrets in source code or config files — use environment variables.
- **Never** use `float64` for monetary values — use `decimal.Decimal`.
- **Never** use global mutable state — pass dependencies via constructor injection.
- **Never** skip the `down` migration — every `up.sql` must have a corresponding `down.sql`.
- **Never** edit `wire_gen.go`, `docs/docs.go`, or sqlc-generated files manually.
- **Never** leave `TODO` / `FIXME` unresolved before finishing a task.
- **Never** violate the dependency direction defined in the ADR. No reverse imports.
- **Never** expose sqlc-generated models in API responses — map to DTOs in `convert.go`.
- **Never** use `*` in SELECT queries — always list columns explicitly.

### Code style

- Follow standard Go conventions: `gofmt`, effective Go, Go Code Review Comments.
- Package names: short, lowercase, no underscores.
- Interface names: `Service`, `OAuthVerifier`, `Sender` — not `IService` or `ServiceInterface`.
- Constructor functions: `New{Type}` (e.g., `NewService`, `NewHandler`, `NewTokenService`).
- Error variables: `Err{Name}` (e.g., `ErrNotFound`, `ErrConflict`).
- Test functions: `Test{Type}{Method}_{Scenario}` (e.g., `TestTokenService_GenerateAccessToken`).
- Package/layer layout and file placement: follow `docs/backend/architecture/tech-decisions.md` (authoritative).

## Pre-Finish Checklist

- [ ] `go vet ./...` has no warnings.
- [ ] `golangci-lint run ./...` is clean.
- [ ] `sqlc generate` runs without errors; generated code is committed.
- [ ] `wire ./cmd/server/` runs without errors; `wire_gen.go` is committed.
- [ ] `swag init` runs without errors; `docs/docs.go` is committed.
- [ ] All new migrations have both `up.sql` and `down.sql`.
- [ ] All new routes are registered in `internal/server/router.go`.
- [ ] All new services/handlers are wired in `cmd/server/wire.go`.
- [ ] Layering and dependency direction match the ADR (`docs/backend/architecture/tech-decisions.md`). No reverse imports.
- [ ] sqlc models are never exposed in API responses — DTOs only.
- [ ] API request/response matches the project's API spec in `docs/backend/<feature>/`.
- [ ] No `fmt.Println`, `log.Println`, or unresolved `TODO`/`FIXME`.
- [ ] No hardcoded secrets, tokens, or passwords.
- [ ] No raw database errors returned to the client.
- [ ] Service-level tests exist for new business logic.
- [ ] `go.mod` / `go.sum` are up to date.
- [ ] Monetary values use `decimal.Decimal`, not `float64`.
- [ ] Swagger annotations added to all new handlers.

## References

- `docs/backend/architecture/tech-decisions.md` — **Authoritative ADR**: package/layer layout, per-layer responsibilities, dependency direction, DI, and testing strategy. Overrides any structural guidance in this skill or its templates.
- `references/CODING_CONVENTIONS.md` — Go coding conventions & best practices (formatting, naming, errors, context, concurrency, testing, security). Read before writing or reviewing Go code.
- `references/FEATURE_TEMPLATES.md` — Index of per-layer scaffolding templates (`references/templates/`: domain, dto, repository, service, handler, sql-and-migration, wiring, testing), aligned with the ADR's layer layout.