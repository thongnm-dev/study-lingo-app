# Feature Scaffolding Templates (Go Backend) — Index

> **Structure is governed by the ADR.** `docs/backend/architecture/tech-decisions.md` defines the authoritative layer layout (`transport`, `service`, `repository`, `domain`, `dtos`), the dependency direction (`transport → service → repository → platform/sqlc`, with `domain`/`dtos` as leaves), and per-layer responsibilities. The templates below are split per layer to mirror that structure — open only the layer you are working on.

Placeholders used throughout:

- `{feature}` → lowercase feature name (e.g. `product`)
- `{Feature}` → PascalCase feature name (e.g. `Product`)
- `{module}` → Go module path (check `go.mod` for the actual value)

## Templates by layer

| Layer | ADR package | Template |
|-------|-------------|----------|
| Domain — entity + business sentinel errors | `internal/domain/` | [`templates/domain.md`](templates/domain.md) |
| DTOs — request/response structs | `internal/dtos/` | [`templates/dto.md`](templates/dto.md) |
| Repository — one file per feature: interface + Postgres impl (wraps sqlc, converts sqlc↔domain) | `internal/repository/{feature}_repository.go` | [`templates/repository.md`](templates/repository.md) |
| Service — one file per feature: interface + business logic (depends on repository interface) | `internal/service/{feature}_service.go` | [`templates/service.md`](templates/service.md) |
| Transport — HTTP handler | `internal/transport/` | [`templates/handler.md`](templates/handler.md) |
| SQL queries + migration | `internal/platform/sqlc/queries/`, `.../migrations/` | [`templates/sql-and-migration.md`](templates/sql-and-migration.md) |
| Wire DI + route registration | `cmd/server/wire.go`, `internal/server/router.go` | [`templates/wiring.md`](templates/wiring.md) |
| Tests (service mocks repository; repository = integration) | next to each file | [`templates/testing.md`](templates/testing.md) |

## Build order for a new feature

Bottom-up, matching the dependency direction:

1. **Migration** (`sql-and-migration.md`) → `make migrate-create name=create_{feature}`
2. **SQL queries** (`sql-and-migration.md`) → `make sqlc`
3. **Domain** (`domain.md`) — entity + sentinel errors
4. **DTOs** (`dto.md`)
5. **Repository** (`repository.md`) — `{feature}_repository.go` (one file per feature): interface + Postgres impl + sqlc→domain convert
6. **Service** (`service.md`) — `{feature}_service.go` (one file per feature): interface + impl + domain→DTO convert
7. **Transport** (`handler.md`) — HTTP handler
8. **Wire + routes** (`wiring.md`) → `make wire`
9. **Swagger** → `make swagger`
10. **Tests** (`testing.md`) → `make test`

## Checklist for a new feature

- [ ] Migration pair created (`up.sql` + `down.sql`); `make sqlc` runs clean
- [ ] `domain/` entity + sentinel errors added (no framework imports)
- [ ] `dtos/` request/response structs with `json` + `validate` tags
- [ ] `repository/{feature}_repository.go` (one file per feature): interface + Postgres impl; converts sqlc ↔ domain; translates `pgx.ErrNoRows` → domain sentinel
- [ ] `service/{feature}_service.go` (one file per feature): interface + impl depends on the **repository interface** (not sqlc); maps domain errors → `AppError`
- [ ] `transport/` handler is thin (bind, validate, call service, respond) with Swagger annotations
- [ ] Repository → service → handler all registered in `cmd/server/wire.go`; `make wire` clean
- [ ] Routes registered in `internal/server/router.go`; handler threaded through `server.New`
- [ ] Request/Response JSON matches the project's API spec
- [ ] Service tests (mock repository) written; `go vet ./...` and `golangci-lint run ./...` pass
- [ ] No `fmt.Println`, no unresolved `TODO`, no `SELECT *`, no reverse imports
