
# Architecture Decisions Record (ADR)

## Stack

| Layer | Technology | Version |
|---|---|---|
| Language | Go | 1.23+ |
| HTTP Framework | Echo v4 | latest |
| Database | PostgreSQL | 14+ |
| DB Driver | pgx v5 | latest |
| Query Generation | sqlc | 1.27+ |
| Migrations | golang-migrate | v4 |
| Auth | JWT (golang-jwt/jwt/v5) | v5 |
| Password Hashing | argon2id (alexedwards/argon2id) | latest |
| DI | Wire (google/wire) | latest |
| Config | Viper | latest |
| Logging | zerolog | latest |
| Validation | go-playground/validator/v10 | v10 |
| Testing | testify + testcontainers-go | latest |
| API Docs | swaggo/swag | latest |
| Linter | golangci-lint | latest |
| Live Reload | air | latest |

---

## Project Structure

> Layer-based package layout: each layer (transport, service, repository, domain, dtos) is a separate package under `internal/`. Shared infrastructure lives in `internal/platform/`.

```
golang-services/                        # project-root
├── cmd/
│   └── server/
│       ├── main.go                     # Entry point: config, DI, start server
│       ├── wire.go                     # Wire DI definitions
│       └── wire_gen.go                 # Generated — never edit manually
│
├── internal/
│   ├── config/
│   │   ├── config.go                   # Viper config struct + loader
│   │   └── config.yaml                 # Default config (dev)
│   │
│   ├── server/
│   │   ├── server.go                   # Echo instance setup, middleware, graceful shutdown
│   │   ├── router.go                   # Route registration (groups all feature routes)
│   │   └── validator.go                # Custom validator (go-playground/validator)
│   │
│   ├── middleware/
│   │   ├── auth.go                     # JWT extraction + context injection
│   │   ├── optional_auth.go            # Optional auth (guest-compatible routes)
│   │   └── logger.go                   # Request/response logging
│   │
│   ├── transport/                      # HTTP handlers — parse request, call service, format response
│   │   ├── handler.go                  # Echo handlers grouped by feature
│   │   └── handler_test.go
│   │
│   ├── dtos/                           # Request/Response DTOs with validation tags
│   │   └── dto.go
│   │
│   ├── service/                        # Business logic — interfaces + implementations
│   │   └── <feature>_service.go        # Per-feature: interface + implementation
│   │
│   ├── repository/                     # Data access — wraps sqlc Queries behind interfaces
│   │   ├── <feature>_repository.go    # Per-feature: interface + PostgreSQL impl (sqlc-backed)
│   │   └── helpers.go                 # Shared pgtype↔Go conversion helpers
│   │
│   ├── domain/                         # Pure domain types — no framework dependencies
│   │   ├── model.go                    # Entity types (no sqlc/echo imports)
│   │   └── errors.go                   # Sentinel errors scoped to business rules
│   │
│   └── platform/                       # Shared infrastructure
│       ├── database/
│       │   ├── postgres.go             # pgxpool connection setup
│       │   ├── tx.go                   # Transaction helper (TxManager)
│       │   └── migrations/             # SQL migration files
│       │
│       ├── sqlc/                       # sqlc generated code
│       │   ├── queries/                # SQL query files per domain
│       │   ├── db.go                   # Generated DBTX interface
│       │   ├── models.go              # Generated model structs
│       │   └── *.sql.go                # Generated query methods
│       │
│       ├── apperror/
│       │   ├── errors.go               # AppError type + sentinel errors
│       │   ├── codes.go                # Error code constants
│       │   ├── dto.go                  # Error response DTOs
│       │   └── handler.go              # Echo error handler (AppError → JSON)
│       │
│       ├── authctx/
│       │   └── context.go              # Auth context helpers (get/set user from ctx)
│       │
│       └── notify/
│           └── sender.go               # Notification service
│
├── docs/                               # Swagger generated docs
│   ├── docs.go
│   ├── swagger.json
│   └── swagger.yaml
│
├── .air.toml                           # Live reload config
├── sqlc.yaml                           # Root sqlc config
├── Makefile
└── go.mod
```

### Key directories

- `cmd/server/` — Application entry point only. No business logic. Wire DI config lives here.
- `internal/` — All application code. Not importable by external packages.
- `internal/transport/` — HTTP handlers. Depends on `service/` and `dtos/`. No business logic.
- `internal/service/` — Business logic. **One file per feature** (`<feature>_service.go`) holding that feature's interface **and** its implementation. Depends on `repository/` interfaces and `domain/` types. Do not gather interfaces into a single `service.go`.
- `internal/repository/` — Data access. **One file per feature** (`<feature>_repository.go`) holding that feature's interface **and** its PostgreSQL implementation (sqlc-backed). Shared conversion helpers live in `helpers.go`. Do not gather interfaces into a single `repository.go`.
- `internal/dtos/` — Request/Response DTOs shared between transport and service layers.
- `internal/domain/` — Pure domain models and sentinel errors. No framework imports (no Echo, no sqlc, no pgx).
- `internal/platform/` — Shared infrastructure: database, apperror, authctx, notify, sqlc. All layers may import platform; platform never imports application layers.

---

## Architecture

```
┌──────────────────────────────────────────────────────────────┐
│              HTTP Layer — transport/ (Echo)                  │
│                                                              │
│  ┌──────────┐  ┌────────────┐  ┌────────────────────────┐    │
│  │ Router   │→ │ Middleware │→ │ Handler                │    │
│  │          │  │ (auth,log) │  │ (bind, validate, call  │    │
│  │          │  │            │  │  service, respond)     │    │
│  └──────────┘  └────────────┘  └────────────────────────┘    │
│                                          │                   │
│                                          │ calls             │
│                                          ▼                   │
├──────────────────────────────────────────────────────────────┤
│                 Service Layer — service/                     │
│                                                              │
│  ┌────────────────────────────────────────────────────────┐  │
│  │ Service interface + implementation                     │  │
│  │ - Orchestrates business rules                          │  │
│  │ - Calls Repository interfaces                          │  │
│  │ - Manages transactions (TxManager)                     │  │
│  │ - Returns domain types or AppError                     │  │
│  └────────────────────────────────────────────────────────┘  │
│                           │                                  │
│                           │ calls                            │
│                           ▼                                  │
├──────────────────────────────────────────────────────────────┤
│              Repository Layer — repository/                  │
│                                                              │
│  ┌────────────────────────────────────────────────────────┐  │
│  │ Repository interface + PostgreSQL implementation       │  │
│  │ - Wraps sqlc Queries behind clean interfaces           │  │
│  │ - Converts sqlc models ↔ domain models                 │  │
│  │ - Hides database details from service layer            │  │
│  └────────────────────────────────────────────────────────┘  │
│                           │                                  │
│                           │ uses                             │
│                           ▼                                  │
├──────────────────────────────────────────────────────────────┤
│               Data Layer — platform/sqlc/ (pgx)              │
│                                                              │
│  ┌───────────────────┐  ┌─────────────────────────────────┐  │
│  │ sqlc Queries      │  │ PostgreSQL via pgxpool          │  │
│  │ (generated)       │  │ - Connection pooling            │  │
│  │ - Type-safe       │  │ - Transactions                  │  │
│  │ - Compile-checked │  │ - Prepared statements           │  │
│  └───────────────────┘  └─────────────────────────────────┘  │
│                                                              │
├──────────────────────────────────────────────────────────────┤
│                  External Services                           │
│                                                              │
│  ┌──────────┐  ┌──────────┐  ┌──────────┐  ┌────────────┐    │
│  │ S3/MinIO │  │  Notify  │  │  OAuth   │  │  Redis     │    │
│  │ (files)  │  │          │  │ (Google  │  │ (cache,    │    │
│  │          │  │          │  │  etc.)   │  │  sessions) │    │
│  └──────────┘  └──────────┘  └──────────┘  └────────────┘    │
└──────────────────────────────────────────────────────────────┘
```

### Layer rules

1. **Handler** (`transport/`) — HTTP concern only. Binds request, validates input, calls service, writes response. No business logic. No direct SQL. Depends on: `service/`, `dtos/`.
2. **Service** (`service/`) — Business logic. **One file per feature** (`<feature>_service.go`) holding both the interface and its implementation. Receives validated DTOs, calls repository interfaces, enforces domain rules, manages transactions. Returns domain types or `AppError`. Depends on: `repository/` (interface), `domain/`, `dtos/`.
3. **Repository** (`repository/`) — Data access abstraction. **One file per feature** (`<feature>_repository.go`) holding both the interface and its PostgreSQL implementation. Wraps sqlc Queries, converts between sqlc models and domain models. Depends on: `platform/sqlc/`, `domain/`.
4. **Domain** (`domain/`) — Pure domain models and sentinel errors. Zero framework dependencies (no Echo, no sqlc, no pgx). All other layers may import domain.
5. **Platform** (`platform/`) — Shared infra (database pool, sqlc, apperror, authctx, notify). All layers may import platform; platform never imports application layers.

### Dependency direction

```
transport/ → service/ → repository/ → platform/sqlc/
    ↓            ↓            ↓
  dtos/       domain/      domain/
```

No layer may import a layer above it. `domain/` and `dtos/` are leaf packages with no upward dependencies.

---

## Configuration

```go
// internal/config/config.go

type Config struct {
    Server   ServerConfig   `mapstructure:"server"`
    Database DatabaseConfig `mapstructure:"database"`
    JWT      JWTConfig      `mapstructure:"jwt"`
    Storage  StorageConfig  `mapstructure:"storage"`
    App      AppConfig      `mapstructure:"app"`
}

type ServerConfig struct {
    Port            int           `mapstructure:"port"`
    ReadTimeout     time.Duration `mapstructure:"read_timeout"`
    WriteTimeout    time.Duration `mapstructure:"write_timeout"`
    ShutdownTimeout time.Duration `mapstructure:"shutdown_timeout"`
    CORSOrigins     []string      `mapstructure:"cors_origins"`
}

type DatabaseConfig struct {
    Host         string `mapstructure:"host"`
    Port         int    `mapstructure:"port"`
    User         string `mapstructure:"user"`
    Password     string `mapstructure:"password"`
    DBName       string `mapstructure:"dbname"`
    SSLMode      string `mapstructure:"sslmode"`
    MaxConns     int32  `mapstructure:"max_conns"`
    MinConns     int32  `mapstructure:"min_conns"`
    MigrationDir string `mapstructure:"migration_dir"`
}

type JWTConfig struct {
    AccessSecret      string        `mapstructure:"access_secret"`
    RefreshSecret     string        `mapstructure:"refresh_secret"`
    AccessExpiration  time.Duration `mapstructure:"access_expiration"`
    RefreshExpiration time.Duration `mapstructure:"refresh_expiration"`
    Issuer            string        `mapstructure:"issuer"`
}

type AppConfig struct {
    BaseURL     string `mapstructure:"base_url"`
    Environment string `mapstructure:"environment"` // dev, staging, prod
}
```

Extend the Config struct with project-specific sections (OAuth, Email, etc.) as needed. All secrets come from environment variables — never hardcode secrets in config files.

---

## Database & Migrations

### Connection pool

```go
// internal/platform/database/postgres.go

func NewPool(ctx context.Context, cfg config.DatabaseConfig) (*pgxpool.Pool, error) {
    dsn := fmt.Sprintf(
        "postgres://%s:%s@%s:%d/%s?sslmode=%s",
        cfg.User, cfg.Password, cfg.Host, cfg.Port, cfg.DBName, cfg.SSLMode,
    )

    poolCfg, err := pgxpool.ParseConfig(dsn)
    if err != nil {
        return nil, fmt.Errorf("parse pool config: %w", err)
    }

    poolCfg.MaxConns = cfg.MaxConns
    poolCfg.MinConns = cfg.MinConns

    pool, err := pgxpool.NewWithConfig(ctx, poolCfg)
    if err != nil {
        return nil, fmt.Errorf("create pool: %w", err)
    }

    if err := pool.Ping(ctx); err != nil {
        return nil, fmt.Errorf("ping database: %w", err)
    }

    return pool, nil
}
```

### Transaction helper

```go
// internal/platform/database/tx.go

type TxManager struct {
    pool *pgxpool.Pool
}

func NewTxManager(pool *pgxpool.Pool) *TxManager {
    return &TxManager{pool: pool}
}

func (tm *TxManager) WithTx(ctx context.Context, fn func(tx pgx.Tx) error) error {
    tx, err := tm.pool.Begin(ctx)
    if err != nil {
        return fmt.Errorf("begin tx: %w", err)
    }
    defer tx.Rollback(ctx)

    if err := fn(tx); err != nil {
        return err
    }

    return tx.Commit(ctx)
}
```

### Migrations

Migration files live in `internal/platform/database/migrations/`. Use `golang-migrate`. Migration naming convention: `{number}_{description}.{up|down}.sql`. Always provide both up and down. Number is zero-padded to 6 digits.

```
000001_init_enums.up.sql
000001_init_enums.down.sql
000002_create_users.up.sql
000002_create_users.down.sql
...
```

---

## sqlc — Type-Safe Queries

### sqlc config

```yaml
# sqlc.yaml (project root)
version: "2"
sql:
  - engine: "postgresql"
    queries: "internal/platform/sqlc/queries/"
    schema: "internal/platform/database/migrations/"
    gen:
      go:
        package: "sqlc"
        out: "internal/platform/sqlc"
        sql_package: "pgx/v5"
        emit_json_tags: true
        emit_empty_slices: true
        emit_pointers_for_null_types: true
        overrides:
          - db_type: "uuid"
            go_type: "github.com/google/uuid.UUID"
          - db_type: "timestamptz"
            go_type: "time.Time"
          - db_type: "numeric"
            go_type: "github.com/shopspring/decimal.Decimal"
          - db_type: "citext"
            go_type: "string"
```

Adjust paths and overrides to match the project's existing sqlc config.

### Query file conventions

One `.sql` file per domain area. Name queries with the operation prefix:

```sql
-- internal/platform/sqlc/queries/products.sql

-- name: GetProductByID :one
SELECT id, name, price, category, is_active, created_at, updated_at
FROM products
WHERE id = $1 AND is_active = true;

-- name: ListProducts :many
SELECT id, name, price, category, is_active, created_at
FROM products
WHERE is_active = true
ORDER BY created_at DESC
LIMIT $1 OFFSET $2;

-- name: CreateProduct :one
INSERT INTO products (name, price, category)
VALUES ($1, $2, $3)
RETURNING *;

-- name: UpdateProduct :one
UPDATE products
SET name = $2, price = $3, category = $4, updated_at = NOW()
WHERE id = $1
RETURNING *;

-- name: DeleteProduct :exec
DELETE FROM products WHERE id = $1;
```

Query naming prefixes:
- `Get*` — SELECT :one
- `List*` — SELECT :many
- `Create*` — INSERT :one
- `Update*` — UPDATE :one or :exec
- `Delete*` — DELETE :exec
- `Count*` — SELECT :one (count)
- `Check*` — SELECT :one (boolean/existence)

---

## HTTP Layer (Echo)

### Router setup

```go
// internal/server/router.go

func RegisterRoutes(
    e *echo.Echo,
    authMW echo.MiddlewareFunc,
    // inject all feature handlers here
    productHandler *product.Handler,
    orderHandler *order.Handler,
    // ...
) {
    v1 := e.Group("/v1")

    // --- Public routes ---
    v1.POST("/auth/register", authHandler.Register)
    v1.POST("/auth/login", authHandler.Login)
    v1.POST("/auth/refresh", authHandler.RefreshToken)

    // --- Authenticated routes ---
    authed := v1.Group("", authMW)

    // Products
    authed.GET("/products", productHandler.List)
    authed.POST("/products", productHandler.Create)
    authed.GET("/products/:productId", productHandler.Get)
    authed.PUT("/products/:productId", productHandler.Update)
    authed.DELETE("/products/:productId", productHandler.Delete)

    // Add more feature routes following the same pattern
}
```

Follow the project's existing route structure and API spec when adding new routes.

### Handler pattern

Every handler follows the same 4-step flow: bind -> validate -> call service -> respond.

```go
// internal/transport/handler.go

type ProductHandler struct {
    service service.ProductService
}

func NewProductHandler(svc service.ProductService) *ProductHandler {
    return &ProductHandler{service: svc}
}

func (h *ProductHandler) Create(c echo.Context) error {
    var req dtos.CreateProductRequest
    if err := c.Bind(&req); err != nil {
        return apperror.ErrBadRequest.WithMessage("invalid request body")
    }
    if err := c.Validate(&req); err != nil {
        return err
    }

    userID := middleware.GetUserID(c)
    result, err := h.service.Create(c.Request().Context(), userID, &req)
    if err != nil {
        return err
    }

    return c.JSON(http.StatusOK, result)
}
```

### DTO conventions

```go
// internal/dtos/product_dto.go

type CreateProductRequest struct {
    Name     string          `json:"name" validate:"required,max=150"`
    Price    decimal.Decimal `json:"price" validate:"required"`
    Category string          `json:"category" validate:"required,max=50"`
}

type UpdateProductRequest struct {
    Name     *string          `json:"name" validate:"omitempty,max=150"`
    Price    *decimal.Decimal `json:"price"`
    Category *string          `json:"category" validate:"omitempty,max=50"`
}

type ProductResponse struct {
    ID        uuid.UUID       `json:"id"`
    Name      string          `json:"name"`
    Price     decimal.Decimal `json:"price"`
    CreatedAt time.Time       `json:"createdAt"`
}
```

DTO naming:
- Request: `{Action}{Entity}Request`
- Response: `{Action}{Entity}Response` or the entity name directly
- Paginated response: embed `PaginationMeta`

```go
type PaginationMeta struct {
    CurrentPage int  `json:"currentPage"`
    TotalPages  int  `json:"totalPages"`
    TotalItems  int  `json:"totalItems"`
    HasMore     bool `json:"hasMore"`
}

type PaginationParams struct {
    Page int `query:"page" validate:"omitempty,min=1"`
    Size int `query:"size" validate:"omitempty,min=1,max=100"`
}

func (p *PaginationParams) Defaults() {
    if p.Page == 0 { p.Page = 1 }
    if p.Size == 0 { p.Size = 20 }
}

func (p *PaginationParams) Offset() int {
    return (p.Page - 1) * p.Size
}
```

---

## Authentication & Authorization

### JWT flow

```
Client                           Server
  │                                │
  │ POST /auth/login               │
  │ {identifier, password}         │
  │ ──────────────────────────────→│
  │                                │ verify password (argon2id)
  │                                │ create auth_session
  │                                │ sign access + refresh tokens
  │ {accessToken, refreshToken}    │
  │ ←──────────────────────────────│
  │                                │
  │ GET /products (Bearer token)   │
  │ ──────────────────────────────→│
  │                                │ middleware: extract + validate JWT
  │                                │ inject userID into context
  │ {products: [...]}              │
  │ ←──────────────────────────────│
  │                                │
  │ POST /auth/refresh             │
  │ {refreshToken}                 │
  │ ──────────────────────────────→│
  │                                │ verify refresh token
  │                                │ rotate: new access + new refresh
  │ {accessToken, refreshToken}    │
  │ ←──────────────────────────────│
```

### Auth middleware

```go
// internal/middleware/auth.go

func AuthMiddleware(tokenService auth.TokenService) echo.MiddlewareFunc {
    return func(next echo.HandlerFunc) echo.HandlerFunc {
        return func(c echo.Context) error {
            token := extractBearerToken(c.Request())
            if token == "" {
                return apperror.ErrUnauthorized
            }

            claims, err := tokenService.ValidateAccessToken(token)
            if err != nil {
                return apperror.ErrUnauthorized
            }

            c.Set("userID", claims.UserID)
            return next(c)
        }
    }
}

func GetUserID(c echo.Context) uuid.UUID {
    id, _ := c.Get("userID").(uuid.UUID)
    return id
}
```

### Role-based checks

Authorization checks live in the service layer, not middleware. The service resolves the user's role and checks permissions:

```go
func (s *groupService) ensureRole(
    ctx context.Context,
    userID uuid.UUID,
    resourceID uuid.UUID,
    requiredRoles ...string,
) error {
    member, err := s.repo.GetMembership(ctx, userID, resourceID)
    if err != nil {
        return apperror.ErrForbidden
    }

    for _, r := range requiredRoles {
        if member.Role == r {
            return nil
        }
    }

    return apperror.ErrForbidden.WithMessage("insufficient permissions")
}
```

---

## Error Handling

### AppError type

```go
// internal/platform/apperror/errors.go

type AppError struct {
    Code       string            `json:"code"`
    Message    string            `json:"message"`
    HTTPStatus int               `json:"-"`
    Fields     map[string]string `json:"fields,omitempty"`
    Err        error             `json:"-"`
}

func (e *AppError) Error() string {
    if e.Err != nil {
        return fmt.Sprintf("%s: %v", e.Message, e.Err)
    }
    return e.Message
}

func (e *AppError) Unwrap() error { return e.Err }

func (e *AppError) WithMessage(msg string) *AppError {
    clone := *e
    clone.Message = msg
    return &clone
}

func (e *AppError) WithFields(fields map[string]string) *AppError {
    clone := *e
    clone.Fields = fields
    return &clone
}

func (e *AppError) Wrap(err error) *AppError {
    clone := *e
    clone.Err = err
    return &clone
}
```

### Sentinel errors

```go
// internal/platform/apperror/codes.go

var (
    ErrBadRequest   = &AppError{Code: "BAD_REQUEST",    HTTPStatus: 400}
    ErrUnauthorized = &AppError{Code: "UNAUTHORIZED",   HTTPStatus: 401}
    ErrForbidden    = &AppError{Code: "FORBIDDEN",      HTTPStatus: 403}
    ErrNotFound     = &AppError{Code: "NOT_FOUND",      HTTPStatus: 404}
    ErrConflict     = &AppError{Code: "CONFLICT",       HTTPStatus: 409}
    ErrBusinessRule = &AppError{Code: "BUSINESS_RULE",  HTTPStatus: 422}
    ErrInternal     = &AppError{Code: "INTERNAL_ERROR", HTTPStatus: 500}
    ErrValidation   = &AppError{Code: "VALIDATION_ERROR", HTTPStatus: 400}
)
```

Add domain-specific sentinel errors as needed per project.

### Echo error handler

```go
// internal/platform/apperror/handler.go

func EchoErrorHandler(err error, c echo.Context) {
    if c.Response().Committed {
        return
    }

    var appErr *AppError
    if errors.As(err, &appErr) {
        c.JSON(appErr.HTTPStatus, echo.Map{
            "error": echo.Map{
                "code":    appErr.Code,
                "message": appErr.Message,
                "fields":  appErr.Fields,
            },
        })
        return
    }

    var he *echo.HTTPError
    if errors.As(err, &he) {
        c.JSON(he.Code, echo.Map{
            "error": echo.Map{
                "code":    http.StatusText(he.Code),
                "message": he.Message,
            },
        })
        return
    }

    zerolog.Ctx(c.Request().Context()).
        Error().Err(err).Msg("unhandled error")

    c.JSON(500, echo.Map{
        "error": echo.Map{
            "code":    "INTERNAL_ERROR",
            "message": "an unexpected error occurred",
        },
    })
}
```

---

## Dependency Injection (Wire)

```go
// cmd/server/wire.go
//go:build wireinject

package main

import (
    "github.com/google/wire"
    // ... imports
)

func InitializeServer(cfg *config.Config) (*server.Server, func(), error) {
    wire.Build(
        // Platform
        database.NewPool,
        database.NewTxManager,
        sqlc.New,

        // Auth
        auth.NewTokenService,

        // Repository: add New<Feature>Postgres for each feature
        repository.NewAuthPostgres,
        repository.NewProductPostgres,

        // Service: add New<Feature>Service for each feature
        service.NewAuthService,
        service.NewProductService,

        // Transport: add New<Feature>Handler for each feature
        transport.NewAuthHandler,
        transport.NewProductHandler,

        // Middleware
        middleware.NewAuthMiddleware,

        // Server
        server.New,
    )
    return nil, nil, nil
}
```

Run `wire ./cmd/server/` to generate `wire_gen.go`. Never edit `wire_gen.go` manually.

---

## Middleware

### Standard middleware stack (applied in order)

```go
// internal/server/server.go

func New(cfg *config.Config, ...) *Server {
    e := echo.New()
    e.HTTPErrorHandler = apperror.EchoErrorHandler
    e.Validator = NewValidator()

    e.Use(middleware.RequestID())
    e.Use(middleware.Logger())
    e.Use(middleware.Recovery())
    e.Use(middleware.CORS(cfg.Server.CORSOrigins))
    e.Use(middleware.RateLimit(100))

    RegisterRoutes(e, authMW, ...)

    return &Server{echo: e, cfg: cfg}
}
```

### Custom validator

```go
// internal/server/validator.go

type CustomValidator struct {
    validator *validator.Validate
}

func NewValidator() *CustomValidator {
    v := validator.New()
    v.RegisterTagNameFunc(func(fld reflect.StructField) string {
        name := strings.SplitN(fld.Tag.Get("json"), ",", 2)[0]
        if name == "-" { return "" }
        return name
    })
    return &CustomValidator{validator: v}
}

func (cv *CustomValidator) Validate(i interface{}) error {
    err := cv.validator.Struct(i)
    if err == nil {
        return nil
    }

    var ve validator.ValidationErrors
    if errors.As(err, &ve) {
        fields := make(map[string]string, len(ve))
        for _, fe := range ve {
            fields[fe.Field()] = fe.Tag()
        }
        return apperror.ErrValidation.
            WithMessage("validation failed").
            WithFields(fields)
    }

    return apperror.ErrBadRequest.WithMessage("invalid input")
}
```

---

## Logging

Use zerolog. Inject a logger into the request context via middleware.

```go
// internal/middleware/logger.go

func Logger() echo.MiddlewareFunc {
    return func(next echo.HandlerFunc) echo.HandlerFunc {
        return func(c echo.Context) error {
            req := c.Request()

            logger := zerolog.New(os.Stdout).With().
                Timestamp().
                Str("request_id", c.Response().Header().Get(echo.HeaderXRequestID)).
                Str("method", req.Method).
                Str("path", req.URL.Path).
                Logger()

            ctx := logger.WithContext(req.Context())
            c.SetRequest(req.WithContext(ctx))

            start := time.Now()
            err := next(c)
            latency := time.Since(start)

            evt := logger.Info()
            if err != nil {
                evt = logger.Error().Err(err)
            }
            evt.
                Int("status", c.Response().Status).
                Dur("latency", latency).
                Msg("request")

            return err
        }
    }
}
```

Usage in service layer:

```go
func (s *productService) Create(ctx context.Context, ...) error {
    log := zerolog.Ctx(ctx)
    log.Info().Str("name", req.Name).Msg("creating resource")
    // ...
}
```

---

## Testing

### Strategy

| What | How | Package |
|---|---|---|
| Service unit tests | Mock `Repository` interfaces | testify/mock |
| Handler unit tests | httptest + echo.NewContext | testify/assert |
| Repository unit tests | Mock `sqlc.Querier` interface | testify/mock |
| Integration tests | testcontainers-go (real PostgreSQL) | testcontainers |
| SQL query tests | Run against real DB, verify sqlc output | testcontainers |

### Service test example

```go
// internal/service/product_service_test.go

func TestProductCreate_Success(t *testing.T) {
    mockRepo := repository.NewMockProductRepository(t)
    txMgr := database.NewMockTxManager()
    svc := service.NewProductService(mockRepo, txMgr)

    expectedID := uuid.New()
    mockRepo.On("Create", mock.Anything, mock.MatchedBy(func(p domain.Product) bool {
        return p.Name == "Widget"
    })).Return(&domain.Product{ID: expectedID, Name: "Widget"}, nil)

    req := &dtos.CreateProductRequest{
        Name:  "Widget",
        Price: decimal.NewFromInt(100),
    }

    result, err := svc.Create(context.Background(), uuid.New(), req)

    assert.NoError(t, err)
    assert.Equal(t, expectedID, result.ID)
    mockRepo.AssertExpectations(t)
}
```

### Integration test with testcontainers

```go
// internal/service/product_integration_test.go

func TestProductIntegration(t *testing.T) {
    if testing.Short() {
        t.Skip("skipping integration test")
    }

    ctx := context.Background()
    pgContainer, connStr := testutil.StartPostgres(ctx, t)
    defer pgContainer.Terminate(ctx)

    pool := testutil.NewPool(ctx, t, connStr)
    testutil.RunMigrations(t, connStr)
    queries := sqlc.New(pool)
    txMgr := database.NewTxManager(pool)
    repo := repository.NewProductPostgres(queries)
    svc := service.NewProductService(repo, txMgr)

    t.Run("create and get", func(t *testing.T) {
        // ... test with real database
    })
}
```

### Test file location

Tests live next to the code they test:
- `internal/service/product_service.go` -> `internal/service/product_service_test.go`
- `internal/transport/handler.go` -> `internal/transport/handler_test.go`
- `internal/repository/product_repository.go` -> `internal/repository/product_repository_test.go`

Integration tests use build tag or `testing.Short()` to skip in quick runs.

---

## Feature Scaffolding

When adding a new feature, touch these files/packages:

| Layer | File to add/modify | What goes here |
|---|---|---|
| Domain | `internal/domain/<feature>_model.go` | Entity types, sentinel errors |
| DTOs | `internal/dtos/<feature>_dto.go` | Request/Response structs with validation tags |
| Repository | `internal/repository/<feature>_repository.go` | Feature repository interface + PostgreSQL implementation wrapping sqlc |
| Service | `internal/service/<feature>_service.go` | Feature service interface + business logic implementation |
| Transport | `internal/transport/<feature>_handler.go` | Echo HTTP handlers |
| SQL | `internal/platform/sqlc/queries/<feature>.sql` | sqlc query definitions |

Then:

1. **Migrations** — If new tables are needed, add migration files in `internal/platform/database/migrations/`.
2. **sqlc** — Run `sqlc generate` to regenerate query code.
3. **DI** — Add constructor calls to `cmd/server/wire.go`, run `wire ./cmd/server/`.
4. **Routes** — Register routes in `internal/server/router.go`.
5. **Tests** — Write service tests (mock repository) and repository tests (mock sqlc Querier) at minimum.

---

## Docker & Deployment

### Docker files (in `deploy/`)

| File | Purpose |
|------|---------|
| `Dockerfile.dev` | Dev multi-stage build |
| `Dockerfile.prod` | Production build (scratch base) |
| `docker-compose.yml` | Dev compose (postgres + api) |
| `docker-compose.prod.yml` | Production compose (+ nginx) |

```bash
cd deploy/

# Development
docker-compose up -d

# Production
docker-compose -f docker-compose.prod.yml up -d
```