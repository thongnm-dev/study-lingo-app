# Testing Templates

> Per the ADR testing strategy: **service** unit tests mock the `repository` interface; **repository** tests run against a real DB (testcontainers-go) or mock `sqlc.Querier`; **handler** tests use `httptest` + `echo`. Tests live next to the code (`{feature}_service_test.go`, etc.). See `docs/backend/architecture/tech-decisions.md`.

Placeholders: `{feature}`, `{Feature}`, `{module}`.

## Mock repository — `internal/repository/mock_{feature}.go`

> Hand-written testify mock implementing `repository.{Feature}Repository` (or generate with mockery). Build-tagged so it never ships in production binaries.

```go
//go:build test || mock

package repository

import (
	"context"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/stretchr/testify/mock"

	"{module}/internal/domain"
)

type Mock{Feature}Repository struct {
	mock.Mock
}

func (m *Mock{Feature}Repository) List(ctx context.Context, limit, offset int32) ([]domain.{Feature}, error) {
	args := m.Called(ctx, limit, offset)
	return args.Get(0).([]domain.{Feature}), args.Error(1)
}

func (m *Mock{Feature}Repository) Count(ctx context.Context) (int64, error) {
	args := m.Called(ctx)
	return args.Get(0).(int64), args.Error(1)
}

func (m *Mock{Feature}Repository) GetByID(ctx context.Context, id uuid.UUID) (domain.{Feature}, error) {
	args := m.Called(ctx, id)
	return args.Get(0).(domain.{Feature}), args.Error(1)
}

func (m *Mock{Feature}Repository) Create(ctx context.Context, input domain.{Feature}) (domain.{Feature}, error) {
	args := m.Called(ctx, input)
	return args.Get(0).(domain.{Feature}), args.Error(1)
}

func (m *Mock{Feature}Repository) Update(ctx context.Context, input domain.{Feature}) (domain.{Feature}, error) {
	args := m.Called(ctx, input)
	return args.Get(0).(domain.{Feature}), args.Error(1)
}

func (m *Mock{Feature}Repository) Delete(ctx context.Context, id uuid.UUID) error {
	return m.Called(ctx, id).Error(0)
}

// WithTx returns the same mock so transactional calls hit the same expectations.
func (m *Mock{Feature}Repository) WithTx(tx pgx.Tx) {Feature}Repository { return m }
```

## Service test — `internal/service/{feature}_service_test.go`

> `Create` runs inside `TxManager.WithTx`, so provide a real `TxManager` backed by
> a test pool, or refactor the tx boundary behind an interface you can fake.
> `GetByID`/`Update`/`Delete`/`List` need no transaction and test cleanly with just
> the mock repository.

```go
package service_test

import (
	"context"
	"testing"

	"github.com/google/uuid"
	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/mock"

	"{module}/internal/domain"
	"{module}/internal/platform/apperror"
	"{module}/internal/repository"
	"{module}/internal/service"
)

func TestService{Feature}_GetByID_NotFound(t *testing.T) {
	repo := &repository.Mock{Feature}Repository{}
	svc := service.New{Feature}Service(repo, nil)

	repo.On("GetByID", mock.Anything, mock.Anything).
		Return(domain.{Feature}{}, domain.Err{Feature}NotFound)

	_, err := svc.GetByID(context.Background(), uuid.New(), uuid.New())

	assert.Error(t, err)
	var appErr *apperror.AppError
	assert.ErrorAs(t, err, &appErr)
	assert.Equal(t, "NOT_FOUND", appErr.Code)
	repo.AssertExpectations(t)
}

func TestService{Feature}_GetByID_Success(t *testing.T) {
	repo := &repository.Mock{Feature}Repository{}
	svc := service.New{Feature}Service(repo, nil)

	id := uuid.New()
	repo.On("GetByID", mock.Anything, id).
		Return(domain.{Feature}{ID: id, Name: "Test"}, nil)

	got, err := svc.GetByID(context.Background(), uuid.New(), id)

	assert.NoError(t, err)
	assert.Equal(t, id, got.ID)
	assert.Equal(t, "Test", got.Name)
	repo.AssertExpectations(t)
}
```

## Repository test — real database (testcontainers)

> `sqlc` does not emit a `Querier` interface unless `emit_interface: true` is set,
> so prefer integration tests against a real PostgreSQL. Guard with `testing.Short()`.

```go
package repository_test

import (
	"context"
	"testing"

	"github.com/stretchr/testify/require"
)

func TestRepository{Feature}_CreateAndGet(t *testing.T) {
	if testing.Short() {
		t.Skip("skipping integration test")
	}
	ctx := context.Background()
	// pool, cleanup := testutil.StartPostgres(ctx, t) ; defer cleanup()
	// repo := repository.New{Feature}Postgres(sqlc.New(pool))
	// ... create, then GetByID, assert round-trip ...
	require.True(t, true)
}
```
