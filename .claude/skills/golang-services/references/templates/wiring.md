# Wire DI & Route Registration Templates

> DI is defined in `cmd/server/wire.go` (regenerate `wire_gen.go` with `make wire` — never edit it by hand). Routes are registered in `internal/server/router.go`. Register **all three layers** (repository → service → handler) for each feature. See `docs/backend/architecture/tech-decisions.md`.

Placeholders: `{feature}`, `{Feature}`.

## Wire — add inside `wire.Build(...)` in `cmd/server/wire.go`

```go
// {Feature}
repository.New{Feature}Postgres,
service.New{Feature}Service,
transport.New{Feature}Handler,
```

Make sure `repository`, `service`, and `transport` packages are imported. Then run `make wire`.

## Server — thread the handler through `server.New`

`RegisterRoutes` and `server.New` receive each feature handler as a parameter:

```go
func New(
	cfg *config.Config,
	// ...existing deps...
	{feature}Handler *transport.{Feature}Handler,
) *Server {
	// ...
	RegisterRoutes(e, authMW, optionalMW /* ...existing handlers... */, {feature}Handler)
	// ...
}
```

## Routes — add inside `RegisterRoutes` in `internal/server/router.go`

```go
func RegisterRoutes(
	e *echo.Echo,
	authMW echo.MiddlewareFunc,
	optionalMW echo.MiddlewareFunc,
	// ...existing handlers...
	{feature}Handler *transport.{Feature}Handler,
) {
	// ...existing groups...

	// {Feature} (authenticated)
	authed := e.Group("/v1", authMW)
	authed.GET("/{feature}s", {feature}Handler.List)
	authed.POST("/{feature}s", {feature}Handler.Create)
	authed.GET("/{feature}s/:{feature}Id", {feature}Handler.Get)
	authed.PUT("/{feature}s/:{feature}Id", {feature}Handler.Update)
	authed.DELETE("/{feature}s/:{feature}Id", {feature}Handler.Delete)
}
```

> Use `optionalMW` instead of `authMW` for routes that also accept a guest
> (deviceSerial) participant.
