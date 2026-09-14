# Repository Layer Template

> Layer: `internal/repository/` — data-access abstraction. **One file per feature** (`{feature}_repository.go`) holds that feature's interface **and** its PostgreSQL implementation. Wraps `sqlc.Queries`, converts sqlc models ↔ `domain`, and hides DB details (translates `pgx.ErrNoRows` → domain sentinel). Shared pgtype↔Go helpers live in `helpers.go`. Do **not** gather interfaces into a single `repository.go`. Depends on: `platform/sqlc`, `domain`. See `docs/backend/architecture/tech-decisions.md`.

Placeholders: `{feature}`, `{Feature}`, `{module}`.

## Feature repository — `internal/repository/{feature}_repository.go`

> Interface + Postgres implementation + feature-specific sqlc→domain convert, all in one file per feature.

```go
package repository

import (
	"context"
	"errors"
	"fmt"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"

	"{module}/internal/domain"
	"{module}/internal/platform/sqlc"
)

type {Feature}Repository interface {
	List(ctx context.Context, limit, offset int32) ([]domain.{Feature}, error)
	Count(ctx context.Context) (int64, error)
	GetByID(ctx context.Context, id uuid.UUID) (domain.{Feature}, error)
	Create(ctx context.Context, input domain.{Feature}) (domain.{Feature}, error)
	Update(ctx context.Context, input domain.{Feature}) (domain.{Feature}, error)
	Delete(ctx context.Context, id uuid.UUID) error
	// WithTx returns a repository bound to the given transaction, so the service
	// can compose multiple repository calls in one TxManager.WithTx block.
	WithTx(tx pgx.Tx) {Feature}Repository
}

type {feature}Postgres struct {
	q *sqlc.Queries
}

func New{Feature}Postgres(q *sqlc.Queries) {Feature}Repository {
	return &{feature}Postgres{q: q}
}

func (r *{feature}Postgres) WithTx(tx pgx.Tx) {Feature}Repository {
	return &{feature}Postgres{q: r.q.WithTx(tx)}
}

func (r *{feature}Postgres) List(ctx context.Context, limit, offset int32) ([]domain.{Feature}, error) {
	rows, err := r.q.List{Feature}s(ctx, sqlc.List{Feature}sParams{Limit: limit, Offset: offset})
	if err != nil {
		return nil, fmt.Errorf("list {feature}s: %w", err)
	}
	out := make([]domain.{Feature}, 0, len(rows))
	for _, row := range rows {
		out = append(out, to{Feature}Domain(row))
	}
	return out, nil
}

func (r *{feature}Postgres) Count(ctx context.Context) (int64, error) {
	n, err := r.q.Count{Feature}s(ctx)
	if err != nil {
		return 0, fmt.Errorf("count {feature}s: %w", err)
	}
	return n, nil
}

func (r *{feature}Postgres) GetByID(ctx context.Context, id uuid.UUID) (domain.{Feature}, error) {
	row, err := r.q.Get{Feature}ByID(ctx, id)
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return domain.{Feature}{}, domain.Err{Feature}NotFound
		}
		return domain.{Feature}{}, fmt.Errorf("get {feature} %s: %w", id, err)
	}
	return to{Feature}Domain(row), nil
}

func (r *{feature}Postgres) Create(ctx context.Context, input domain.{Feature}) (domain.{Feature}, error) {
	row, err := r.q.Create{Feature}(ctx, sqlc.Create{Feature}Params{
		Name:      input.Name,
		Amount:    input.Amount,
		CreatedBy: input.CreatedBy,
	})
	if err != nil {
		return domain.{Feature}{}, fmt.Errorf("create {feature}: %w", err)
	}
	return to{Feature}Domain(row), nil
}

func (r *{feature}Postgres) Update(ctx context.Context, input domain.{Feature}) (domain.{Feature}, error) {
	row, err := r.q.Update{Feature}(ctx, sqlc.Update{Feature}Params{
		ID:     input.ID,
		Name:   input.Name,
		Amount: input.Amount,
	})
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return domain.{Feature}{}, domain.Err{Feature}NotFound
		}
		return domain.{Feature}{}, fmt.Errorf("update {feature} %s: %w", input.ID, err)
	}
	return to{Feature}Domain(row), nil
}

func (r *{feature}Postgres) Delete(ctx context.Context, id uuid.UUID) error {
	if err := r.q.Delete{Feature}(ctx, id); err != nil {
		return fmt.Errorf("delete {feature} %s: %w", id, err)
	}
	return nil
}

// to{Feature}Domain maps the sqlc row to the domain entity (feature-specific).
func to{Feature}Domain(m sqlc.{Feature}) domain.{Feature} {
	return domain.{Feature}{
		ID:        m.ID,
		Name:      m.Name,
		Amount:    m.Amount,
		CreatedBy: m.CreatedBy,
		CreatedAt: m.CreatedAt,
		UpdatedAt: m.UpdatedAt,
	}
}
```

## Shared helpers — `internal/repository/helpers.go` (create once for the package)

> Generic pgtype/sqlc-nullable → plain-Go conversions reused across feature
> repositories. Keep these out of the per-feature files so they are declared once.

```go
package repository

import (
	"github.com/google/uuid"
	"github.com/jackc/pgx/v5/pgtype"
)

func uuidOrNil(u pgtype.UUID) uuid.UUID {
	if u.Valid {
		return uuid.UUID(u.Bytes)
	}
	return uuid.Nil
}

func strOrEmpty(s *string) string {
	if s == nil {
		return ""
	}
	return *s
}
```
