# Go Coding Conventions — Best Practices

> Coding convention for the `golang-services` backend (Go 1.23+, Echo, pgx, sqlc, zerolog).
> Rules use the enforcement levels from the project `CLAUDE.md`:
> **`[MANDATORY]`** must follow · **`[RECOMMENDED]`** should follow · **`[REFERENCE]`** apply as appropriate.
> Baseline references: [Effective Go](https://go.dev/doc/effective_go), [Go Code Review Comments](https://go.dev/wiki/CodeReviewComments), [Uber Go Style Guide](https://github.com/uber-go/guide/blob/master/style.md).

---

## 1. Formatting & Tooling

- `[MANDATORY]` All code is formatted with `gofmt` / `goimports`. No manually formatted code.
- `[MANDATORY]` `go vet ./...` and `golangci-lint run ./...` must be clean before finishing a task.
- `[MANDATORY]` Group imports into three blocks separated by blank lines: stdlib, third-party, internal (`goimports -local` ordering).
- `[RECOMMENDED]` Keep lines readable (~120 cols). Break long function signatures and call chains across lines.
- `[REFERENCE]` Prefer tabs for indentation (gofmt default); never mix tabs and spaces.

```go
import (
	"context"
	"errors"

	"github.com/labstack/echo/v4"
	"github.com/shopspring/decimal"

	"github.com/org/share_expenses/internal/apperror"
)
```

---

## 2. Naming

- `[MANDATORY]` Package names: short, lowercase, singular, no underscores or camelCase (`user`, `expense`, not `users`, `expenseService`).
- `[MANDATORY]` Exported identifiers use `PascalCase`; unexported use `camelCase`. No `snake_case` in Go identifiers.
- `[MANDATORY]` Initialisms keep a consistent case: `userID`, `HTTPServer`, `apiURL` — not `userId`, `HttpServer`, `apiUrl`.
- `[MANDATORY]` Interface names describe behavior: `Service`, `Sender`, `OAuthVerifier`. Never `IService` / `ServiceInterface`.
- `[MANDATORY]` Constructors are `New{Type}` (`NewService`, `NewHandler`); error vars are `Err{Name}` (`ErrNotFound`).
- `[RECOMMENDED]` Don't stutter: in package `user`, name the type `Service` not `UserService` (callers write `user.Service`).
- `[RECOMMENDED]` Receiver names are short and consistent across a type (`s *service`, not `this`/`self`).
- `[RECOMMENDED]` Avoid `Get` prefix on getters (`u.Name()`, not `u.GetName()`) unless mirroring a generated/3rd-party API.

---

## 3. Package Design

- `[MANDATORY]` Respect the dependency direction defined in `docs/backend/architecture/tech-decisions.md`. No reverse imports.
- `[MANDATORY]` No import cycles. Shared infra lives under `internal/platform/`.
- `[MANDATORY]` Package/layer layout and file placement follow `docs/backend/architecture/tech-decisions.md` (authoritative).
- `[RECOMMENDED]` Keep packages cohesive — one responsibility per package. Avoid `util`/`common`/`helpers` dumping grounds.
- `[RECOMMENDED]` Export the minimum surface area. Default to unexported until a caller outside the package needs it.

---

## 4. Error Handling

- `[MANDATORY]` Always handle errors. Never discard with `_` unless intentional and commented why.
- `[MANDATORY]` Wrap with context using `%w` so the chain stays inspectable: `fmt.Errorf("load user %s: %w", id, err)`.
- `[MANDATORY]` Compare errors with `errors.Is` / `errors.As`, never with `==` on wrapped errors or by string matching.
- `[MANDATORY]` Service methods return `*apperror.AppError` for all expected errors; wrap unexpected infra errors with `apperror.ErrInternal.Wrap(err)`.
- `[MANDATORY]` Never return raw database/driver errors to the client. Never use `panic` for control flow.
- `[MANDATORY]` Clone sentinels with `.WithMessage()` / `.WithFields()` — never mutate the shared original.
- `[RECOMMENDED]` Add context at each layer boundary, not on every line; avoid double-wrapping the same message.
- `[RECOMMENDED]` Error strings are lowercase, no trailing punctuation (`"user not found"`, not `"User not found."`).

```go
u, err := s.q.GetUserByID(ctx, id)
if err != nil {
	if errors.Is(err, pgx.ErrNoRows) {
		return nil, apperror.ErrNotFound.WithMessage("user not found")
	}
	return nil, apperror.ErrInternal.Wrap(err)
}
```

---

## 5. Context

- `[MANDATORY]` `context.Context` is the first parameter of every service/repo/query method: `func (s *service) Foo(ctx context.Context, ...)`.
- `[MANDATORY]` Never store a `context.Context` in a struct field. Pass it explicitly.
- `[MANDATORY]` Propagate the request context end-to-end so cancellation and deadlines flow to the DB.
- `[RECOMMENDED]` Use typed keys for context values (`authctx`), never bare strings.
- `[REFERENCE]` Don't pass `nil` context; use `context.TODO()` only as a temporary placeholder in scaffolding.

---

## 6. Concurrency

- `[MANDATORY]` Don't leak goroutines: every spawned goroutine must have a clear exit (context cancel, closed channel, or `WaitGroup`).
- `[MANDATORY]` Guard shared mutable state with a mutex or channel; run tests with `-race` for concurrent code.
- `[MANDATORY]` No global mutable state — pass dependencies via constructor injection.
- `[RECOMMENDED]` Prefer `errgroup` for fan-out work that can fail; bound parallelism with a semaphore/worker pool.
- `[RECOMMENDED]` The party that creates a channel owns closing it; never close from the receiver side.

---

## 7. Interfaces & Abstraction

- `[MANDATORY]` Define interfaces at the consumer, not the producer. Keep them small (1–3 methods).
- `[MANDATORY]` Accept interfaces, return concrete types from constructors.
- `[RECOMMENDED]` Don't create an interface for a single implementation unless it's needed for mocking in tests.
- `[REFERENCE]` Verify interface satisfaction at compile time when useful: `var _ Service = (*service)(nil)`.

---

## 8. Structs, Types & Data

- `[MANDATORY]` Use `decimal.Decimal` (shopspring) for all monetary amounts — never `float64`.
- `[MANDATORY]` Use `uuid.UUID` for all entity IDs and `time.Time` (with timezone) for timestamps; serialize ISO-8601 with offset.
- `[MANDATORY]` Never expose sqlc-generated models in API responses — map to DTOs in `convert.go`.
- `[MANDATORY]` DTOs carry `json` and `validate` tags; validate at the HTTP boundary (handler), trust data inside the service.
- `[RECOMMENDED]` Use field names in struct literals (`User{Name: n}`), not positional values.
- `[RECOMMENDED]` Return early to reduce nesting; keep the happy path at the leftmost indentation.
- `[REFERENCE]` Use pointers for optional fields / nullable columns; value types otherwise. Don't return pointers to slices/maps.

---

## 9. Comments & Documentation

- `[MANDATORY]` Every exported type, func, and package has a doc comment starting with the identifier name.
- `[MANDATORY]` Add Swagger godoc annotations to every HTTP handler.
- `[MANDATORY]` No `TODO` / `FIXME` left unresolved when finishing a task.
- `[RECOMMENDED]` Comment the *why*, not the *what*; let names carry the *what*.

---

## 10. Testing

- `[MANDATORY]` Write at least service-level unit tests for every feature; `make test` must pass.
- `[MANDATORY]` Test names: `Test{Type}{Method}_{Scenario}` (e.g. `TestTokenService_GenerateAccessToken_Expired`).
- `[MANDATORY]` Run concurrent code with `-race`. Tests must not depend on execution order or wall-clock sleeps.
- `[RECOMMENDED]` Use table-driven tests with `t.Run` subtests; mark independent tests `t.Parallel()`.
- `[RECOMMENDED]` Use `testify/require` for fatal assertions, `testify/assert` for soft checks. Mock `sqlc.Queries` at the service boundary.
- `[REFERENCE]` Use `testcontainers-go` for integration tests that need a real PostgreSQL.

```go
func TestExpenseService_Split_Uneven(t *testing.T) {
	tests := []struct {
		name    string
		total   decimal.Decimal
		members int
		want    []decimal.Decimal
	}{
		// ...cases
	}
	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			// arrange / act / assert
		})
	}
}
```

---

## 11. Logging & Observability

- `[MANDATORY]` Use `zerolog.Ctx(ctx)` for structured logging. Never `fmt.Println` / `log.Println` / `log.Printf`.
- `[MANDATORY]` Never log secrets, tokens, passwords, or full PII.
- `[RECOMMENDED]` Log at the boundary where the error is handled, not at every return; use levels deliberately (`Error` for actionable failures, `Info` for lifecycle, `Debug` for detail).
- `[RECOMMENDED]` Attach structured fields (`.Str("user_id", id)`) instead of formatting them into the message.

---

## 12. Database & SQL

- `[MANDATORY]` Never use `SELECT *` — list columns explicitly. Name query files by domain, not by table.
- `[MANDATORY]` Use `TxManager.WithTx` for any operation that modifies multiple tables.
- `[MANDATORY]` Every `up.sql` migration has a matching `down.sql`.
- `[MANDATORY]` Never edit generated files by hand (`wire_gen.go`, `docs/docs.go`, sqlc output). Regenerate via `make sqlc` / `make wire` / `make swagger`.
- `[RECOMMENDED]` Always pass `ctx` to query methods so DB calls honor request cancellation.

---

## 13. Security

- `[MANDATORY]` Never hardcode secrets — load from environment / config (Viper).
- `[MANDATORY]` Hash passwords with argon2id; hash tokens with SHA-256. Never store plaintext credentials.
- `[MANDATORY]` Validate and sanitize all input at the HTTP boundary; rely on parameterized sqlc queries (no string-built SQL).
- `[MANDATORY]` Get the authenticated user via `authctx.GetUserID(c)` — never trust a client-supplied user ID in the body.

---

## Quick Do / Do NOT

| Do | Do NOT |
|----|--------|
| Return `*AppError` from services | Return raw DB errors to clients |
| `ctx context.Context` as first param | Store `ctx` in a struct |
| `decimal.Decimal` for money | `float64` for money |
| Wrap errors with `%w` + `errors.Is/As` | Compare errors by string |
| Map sqlc models → DTOs in `convert.go` | Expose sqlc models in responses |
| `zerolog.Ctx(ctx)` | `fmt.Println` / `log.Println` |
| Explicit column lists in SQL | `SELECT *` |
| Constructor injection | Global mutable state |
| Small consumer-side interfaces | `IService` / fat interfaces |
| Regenerate generated files | Hand-edit `wire_gen.go` / sqlc output |
