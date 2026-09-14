# Domain Layer Template

> Layer: `internal/domain/` — pure entity types and business sentinel errors. **No framework imports** (no Echo, no sqlc, no pgx). All other layers may import `domain`. See `docs/backend/architecture/tech-decisions.md`.

Placeholders: `{feature}` (lowercase, e.g. `product`), `{Feature}` (PascalCase, e.g. `Product`), `{module}` (Go module path from `go.mod`).

## Entity — `internal/domain/{feature}_model.go`

```go
package domain

import (
	"time"

	"github.com/google/uuid"
	"github.com/shopspring/decimal"
)

// {Feature} is the domain entity. It carries no persistence or transport
// concerns — no sqlc, pgx, echo, or json tags.
type {Feature} struct {
	ID        uuid.UUID
	Name      string
	Amount    decimal.Decimal
	CreatedBy uuid.UUID
	CreatedAt time.Time
	UpdatedAt time.Time
}
```

## Sentinel errors — `internal/domain/errors.go`

> One `errors.go` for the whole domain package. Add per-feature sentinels here.
> The repository translates DB errors into these; the service maps these to
> `apperror.AppError` at the boundary. Domain never imports `apperror`.

```go
package domain

import "errors"

var (
	Err{Feature}NotFound = errors.New("{feature} not found")
)
```
