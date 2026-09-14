# SQL Queries & Migration Templates

> `sqlc` queries live in `internal/platform/sqlc/queries/{feature}.sql` (named by domain, not table). Migrations live in `internal/platform/database/migrations/`. Every `up.sql` has a matching `down.sql`. Never use `SELECT *` in queries the app maps by column. See `docs/backend/architecture/tech-decisions.md`.

Placeholders: `{feature}`, `{Feature}`, `{number}` (zero-padded, 6 digits).

## sqlc queries — `internal/platform/sqlc/queries/{feature}.sql`

```sql
-- name: List{Feature}s :many
SELECT id, name, amount, created_by, created_at, updated_at
FROM {feature}s
ORDER BY created_at DESC
LIMIT $1 OFFSET $2;

-- name: Count{Feature}s :one
SELECT COUNT(*) FROM {feature}s;

-- name: Get{Feature}ByID :one
SELECT id, name, amount, created_by, created_at, updated_at
FROM {feature}s
WHERE id = $1;

-- name: Create{Feature} :one
INSERT INTO {feature}s (name, amount, created_by)
VALUES ($1, $2, $3)
RETURNING id, name, amount, created_by, created_at, updated_at;

-- name: Update{Feature} :one
UPDATE {feature}s
SET name = $2, amount = $3, updated_at = NOW()
WHERE id = $1
RETURNING id, name, amount, created_by, created_at, updated_at;

-- name: Delete{Feature} :exec
DELETE FROM {feature}s
WHERE id = $1;
```

Regenerate: `make sqlc`.

## Migration up — `internal/platform/database/migrations/{number}_create_{feature}.up.sql`

```sql
CREATE TABLE {feature}s (
    id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name        VARCHAR(150) NOT NULL,
    amount      NUMERIC(14,2) NOT NULL CHECK (amount >= 0),
    created_by  UUID NOT NULL REFERENCES users(id),
    created_at  TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at  TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_{feature}s_created_by ON {feature}s(created_by);
```

## Migration down — `internal/platform/database/migrations/{number}_create_{feature}.down.sql`

```sql
DROP TABLE IF EXISTS {feature}s;
```

Create the pair with: `make migrate-create name=create_{feature}`.
