-- name: ListEnrollments :many
SELECT language_code, current_level_id, reason, daily_minutes, settings, is_hidden, last_opened_at
FROM learning.enrollment WHERE user_id = @user_id
ORDER BY last_opened_at DESC NULLS LAST, created_at;

-- name: SaveEnrollment :one
-- Trường không gửi thì giữ giá trị đang có. default_level_id chỉ dùng khi thêm ngôn ngữ lần đầu.
INSERT INTO learning.enrollment AS e (user_id, language_code, current_level_id, reason, daily_minutes, settings, is_hidden)
VALUES (@user_id, @language_code, coalesce(sqlc.narg(level_id)::uuid, @default_level_id::uuid), sqlc.narg(reason),
  coalesce(sqlc.narg(daily_minutes)::smallint, 10), @settings, coalesce(sqlc.narg(is_hidden)::boolean, false))
ON CONFLICT (user_id, language_code) DO UPDATE SET
  current_level_id = coalesce(sqlc.narg(level_id)::uuid, e.current_level_id),
  reason = coalesce(sqlc.narg(reason), e.reason),
  daily_minutes = coalesce(sqlc.narg(daily_minutes)::smallint, e.daily_minutes),
  settings = e.settings || excluded.settings,
  is_hidden = coalesce(sqlc.narg(is_hidden)::boolean, e.is_hidden)
RETURNING language_code, current_level_id, reason, daily_minutes, settings, is_hidden, last_opened_at;

-- name: OpenEnrollment :execrows
UPDATE learning.enrollment SET last_opened_at = now()
WHERE user_id = @user_id AND language_code = @language_code AND NOT is_hidden;
