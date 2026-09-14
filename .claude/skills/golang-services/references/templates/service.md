# Service Layer Template

> Layer: `internal/service/` — business logic. **One file per feature** (`{feature}_service.go`) holds that feature's interface **and** its implementation. Depends on **repository interfaces** (never sqlc directly), `domain`, and `dtos`. Manages transactions via `TxManager`. Returns DTOs or `*apperror.AppError`. Do **not** gather interfaces into a single `service.go`. See `docs/backend/architecture/tech-decisions.md`.

Placeholders: `{feature}`, `{Feature}`, `{module}`.

## Feature service — `internal/service/{feature}_service.go`

> Interface + implementation in one file per feature.

```go
package service

import (
	"context"
	"errors"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/rs/zerolog"

	"{module}/internal/domain"
	"{module}/internal/dtos"
	"{module}/internal/platform/apperror"
	"{module}/internal/platform/database"
	"{module}/internal/repository"
)

type {Feature}Service interface {
	List(ctx context.Context, userID uuid.UUID, params *dtos.List{Feature}Params) (*dtos.{Feature}ListResponse, error)
	GetByID(ctx context.Context, userID, id uuid.UUID) (*dtos.{Feature}Response, error)
	Create(ctx context.Context, userID uuid.UUID, req *dtos.Create{Feature}Request) (*dtos.{Feature}Response, error)
	Update(ctx context.Context, userID, id uuid.UUID, req *dtos.Update{Feature}Request) (*dtos.{Feature}Response, error)
	Delete(ctx context.Context, userID, id uuid.UUID) error
}

type {feature}Service struct {
	repo  repository.{Feature}Repository
	txMgr *database.TxManager
}

func New{Feature}Service(repo repository.{Feature}Repository, txMgr *database.TxManager) {Feature}Service {
	return &{feature}Service{repo: repo, txMgr: txMgr}
}

func (s *{feature}Service) List(ctx context.Context, userID uuid.UUID, params *dtos.List{Feature}Params) (*dtos.{Feature}ListResponse, error) {
	items, err := s.repo.List(ctx, int32(params.Size), int32(params.Offset()))
	if err != nil {
		return nil, apperror.ErrInternal.Wrap(err)
	}
	count, err := s.repo.Count(ctx)
	if err != nil {
		return nil, apperror.ErrInternal.Wrap(err)
	}

	totalPages := 0
	if params.Size > 0 {
		totalPages = int((count + int64(params.Size) - 1) / int64(params.Size))
	}
	return &dtos.{Feature}ListResponse{
		Items:       to{Feature}ResponseList(items),
		CurrentPage: params.Page,
		TotalPages:  totalPages,
		TotalItems:  int(count),
		HasMore:     int64(params.Page*params.Size) < count,
	}, nil
}

func (s *{feature}Service) GetByID(ctx context.Context, userID, id uuid.UUID) (*dtos.{Feature}Response, error) {
	item, err := s.repo.GetByID(ctx, id)
	if err != nil {
		return nil, mapDomainError(err)
	}
	return to{Feature}Response(item), nil
}

func (s *{feature}Service) Create(ctx context.Context, userID uuid.UUID, req *dtos.Create{Feature}Request) (*dtos.{Feature}Response, error) {
	log := zerolog.Ctx(ctx)

	var created domain.{Feature}
	err := s.txMgr.WithTx(ctx, func(tx pgx.Tx) error {
		var e error
		created, e = s.repo.WithTx(tx).Create(ctx, domain.{Feature}{
			Name:      req.Name,
			Amount:    req.Amount,
			CreatedBy: userID,
		})
		return e
	})
	if err != nil {
		return nil, apperror.ErrInternal.Wrap(err)
	}

	log.Info().Str("id", created.ID.String()).Msg("{feature} created")
	return to{Feature}Response(created), nil
}

func (s *{feature}Service) Update(ctx context.Context, userID, id uuid.UUID, req *dtos.Update{Feature}Request) (*dtos.{Feature}Response, error) {
	current, err := s.repo.GetByID(ctx, id)
	if err != nil {
		return nil, mapDomainError(err)
	}
	if req.Name != nil {
		current.Name = *req.Name
	}
	if req.Amount != nil {
		current.Amount = *req.Amount
	}

	updated, err := s.repo.Update(ctx, current)
	if err != nil {
		return nil, mapDomainError(err)
	}
	return to{Feature}Response(updated), nil
}

func (s *{feature}Service) Delete(ctx context.Context, userID, id uuid.UUID) error {
	if err := s.repo.Delete(ctx, id); err != nil {
		return mapDomainError(err)
	}
	return nil
}

// mapDomainError translates domain sentinel errors into client-facing AppErrors.
func mapDomainError(err error) error {
	if errors.Is(err, domain.Err{Feature}NotFound) {
		return apperror.ErrNotFound.WithMessage("{feature} not found")
	}
	return apperror.ErrInternal.Wrap(err)
}
```

## Convert (domain → DTO) — `internal/service/{feature}_convert.go`

```go
package service

import (
	"{module}/internal/domain"
	"{module}/internal/dtos"
)

func to{Feature}Response(m domain.{Feature}) *dtos.{Feature}Response {
	return &dtos.{Feature}Response{
		ID:        m.ID,
		Name:      m.Name,
		Amount:    m.Amount,
		CreatedAt: m.CreatedAt,
		UpdatedAt: m.UpdatedAt,
	}
}

func to{Feature}ResponseList(items []domain.{Feature}) []dtos.{Feature}Response {
	out := make([]dtos.{Feature}Response, 0, len(items))
	for _, m := range items {
		out = append(out, *to{Feature}Response(m))
	}
	return out
}
```
