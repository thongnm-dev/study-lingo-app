# DTO Layer Template

> Layer: `internal/dtos/` — request/response structs with `json` + `validate` tags, shared between transport and service. Leaf package. See `docs/backend/architecture/tech-decisions.md`.

Placeholders: `{feature}`, `{Feature}`, `{module}`.

## `internal/dtos/{feature}_dto.go`

```go
package dtos

import (
	"time"

	"github.com/google/uuid"
	"github.com/shopspring/decimal"
)

// --- Requests ---

type List{Feature}Params struct {
	Page int `query:"page" validate:"omitempty,min=1"`
	Size int `query:"size" validate:"omitempty,min=1,max=100"`
}

func (p *List{Feature}Params) Defaults() {
	if p.Page == 0 {
		p.Page = 1
	}
	if p.Size == 0 {
		p.Size = 20
	}
}

func (p *List{Feature}Params) Offset() int {
	return (p.Page - 1) * p.Size
}

type Create{Feature}Request struct {
	Name   string          `json:"name" validate:"required,max=150"`
	Amount decimal.Decimal `json:"amount" validate:"required"`
}

type Update{Feature}Request struct {
	Name   *string          `json:"name" validate:"omitempty,max=150"`
	Amount *decimal.Decimal `json:"amount"`
}

// --- Responses ---

type {Feature}Response struct {
	ID        uuid.UUID       `json:"id"`
	Name      string          `json:"name"`
	Amount    decimal.Decimal `json:"amount"`
	CreatedAt time.Time       `json:"createdAt"`
	UpdatedAt time.Time       `json:"updatedAt"`
}

type {Feature}ListResponse struct {
	Items       []{Feature}Response `json:"items"`
	CurrentPage int                 `json:"currentPage"`
	TotalPages  int                 `json:"totalPages"`
	TotalItems  int                 `json:"totalItems"`
	HasMore     bool                `json:"hasMore"`
}

// PaginationMeta may be embedded in any paginated response instead of repeating
// the four fields above.
type PaginationMeta struct {
	CurrentPage int  `json:"currentPage"`
	TotalPages  int  `json:"totalPages"`
	TotalItems  int  `json:"totalItems"`
	HasMore     bool `json:"hasMore"`
}
```

> The `domain.{Feature} → dtos.{Feature}Response` mapping lives in the **service**
> layer (`service/{feature}_convert.go`), so `dtos` stays a pure leaf and does not
> import `domain`.
