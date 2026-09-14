# Transport (Handler) Layer Template

> Layer: `internal/transport/` — HTTP glue only. One handler file per feature. Binds request, validates, calls the **service interface**, writes the response. No business logic, no direct SQL. Depends on: `service`, `dtos`, `platform/apperror`, `platform/authctx`. See `docs/backend/architecture/tech-decisions.md`.

Placeholders: `{feature}`, `{Feature}`, `{module}`.

## `internal/transport/{feature}_handler.go`

```go
package transport

import (
	"net/http"

	"github.com/google/uuid"
	"github.com/labstack/echo/v4"

	"{module}/internal/dtos"
	"{module}/internal/platform/apperror"
	"{module}/internal/platform/authctx"
	"{module}/internal/service"
)

type {Feature}Handler struct {
	service service.{Feature}Service
}

func New{Feature}Handler(svc service.{Feature}Service) *{Feature}Handler {
	return &{Feature}Handler{service: svc}
}

// List godoc
//
//	@Summary	List {feature}s
//	@Tags		{Feature}s
//	@Produce	json
//	@Param		page	query		int	false	"Page number"
//	@Param		size	query		int	false	"Page size"
//	@Success	200		{object}	dtos.{Feature}ListResponse
//	@Failure	400		{object}	apperror.ErrorResponse
//	@Failure	500		{object}	apperror.ErrorResponse
//	@Router		/{feature}s [get]
func (h *{Feature}Handler) List(c echo.Context) error {
	var params dtos.List{Feature}Params
	if err := c.Bind(&params); err != nil {
		return apperror.ErrBadRequest.WithMessage("invalid query parameters")
	}
	params.Defaults()

	result, err := h.service.List(c.Request().Context(), authctx.GetUserID(c), &params)
	if err != nil {
		return err
	}
	return c.JSON(http.StatusOK, result)
}

// Get godoc
//
//	@Summary	Get a {feature} by ID
//	@Tags		{Feature}s
//	@Produce	json
//	@Param		{feature}Id	path		string	true	"{Feature} ID"
//	@Success	200			{object}	dtos.{Feature}Response
//	@Failure	400			{object}	apperror.ErrorResponse
//	@Failure	404			{object}	apperror.ErrorResponse
//	@Router		/{feature}s/{{feature}Id} [get]
func (h *{Feature}Handler) Get(c echo.Context) error {
	id, err := uuid.Parse(c.Param("{feature}Id"))
	if err != nil {
		return apperror.ErrBadRequest.WithMessage("invalid id")
	}

	result, err := h.service.GetByID(c.Request().Context(), authctx.GetUserID(c), id)
	if err != nil {
		return err
	}
	return c.JSON(http.StatusOK, result)
}

// Create godoc
//
//	@Summary	Create a {feature}
//	@Tags		{Feature}s
//	@Accept		json
//	@Produce	json
//	@Param		body	body		dtos.Create{Feature}Request	true	"Payload"
//	@Success	200		{object}	dtos.{Feature}Response
//	@Failure	400		{object}	apperror.ErrorResponse
//	@Failure	500		{object}	apperror.ErrorResponse
//	@Router		/{feature}s [post]
func (h *{Feature}Handler) Create(c echo.Context) error {
	var req dtos.Create{Feature}Request
	if err := c.Bind(&req); err != nil {
		return apperror.ErrBadRequest.WithMessage("invalid request body")
	}
	if err := c.Validate(&req); err != nil {
		return err
	}

	result, err := h.service.Create(c.Request().Context(), authctx.GetUserID(c), &req)
	if err != nil {
		return err
	}
	return c.JSON(http.StatusOK, result)
}

// Update godoc
//
//	@Summary	Update a {feature}
//	@Tags		{Feature}s
//	@Accept		json
//	@Produce	json
//	@Param		{feature}Id	path		string						true	"{Feature} ID"
//	@Param		body		body		dtos.Update{Feature}Request	true	"Payload"
//	@Success	200			{object}	dtos.{Feature}Response
//	@Failure	400			{object}	apperror.ErrorResponse
//	@Failure	404			{object}	apperror.ErrorResponse
//	@Router		/{feature}s/{{feature}Id} [put]
func (h *{Feature}Handler) Update(c echo.Context) error {
	id, err := uuid.Parse(c.Param("{feature}Id"))
	if err != nil {
		return apperror.ErrBadRequest.WithMessage("invalid id")
	}

	var req dtos.Update{Feature}Request
	if err := c.Bind(&req); err != nil {
		return apperror.ErrBadRequest.WithMessage("invalid request body")
	}
	if err := c.Validate(&req); err != nil {
		return err
	}

	result, err := h.service.Update(c.Request().Context(), authctx.GetUserID(c), id, &req)
	if err != nil {
		return err
	}
	return c.JSON(http.StatusOK, result)
}

// Delete godoc
//
//	@Summary	Delete a {feature}
//	@Tags		{Feature}s
//	@Produce	json
//	@Param		{feature}Id	path		string	true	"{Feature} ID"
//	@Success	200			{object}	map[string]bool
//	@Failure	400			{object}	apperror.ErrorResponse
//	@Failure	404			{object}	apperror.ErrorResponse
//	@Router		/{feature}s/{{feature}Id} [delete]
func (h *{Feature}Handler) Delete(c echo.Context) error {
	id, err := uuid.Parse(c.Param("{feature}Id"))
	if err != nil {
		return apperror.ErrBadRequest.WithMessage("invalid id")
	}

	if err := h.service.Delete(c.Request().Context(), authctx.GetUserID(c), id); err != nil {
		return err
	}
	return c.JSON(http.StatusOK, echo.Map{"success": true})
}
```
