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

-- name: GetEnrollment :one
SELECT current_level_id FROM learning.enrollment
WHERE user_id = @user_id AND language_code = @language_code AND NOT is_hidden;

-- name: LockEnrollment :one
-- Các lượt nộp cùng lúc của một người trong một ngôn ngữ phải chờ nhau.
SELECT 1::int FROM learning.enrollment
WHERE user_id = @user_id AND language_code = @language_code AND NOT is_hidden FOR UPDATE;

-- name: ListProgress :many
SELECT unit_id, status, updated_at FROM learning.unit_progress WHERE user_id = @user_id AND language_code = @language_code;

-- name: GetProgress :one
SELECT position, saved_at, finished_at FROM learning.unit_progress WHERE user_id = @user_id AND unit_id = @unit_id;

-- name: SavePosition :exec
-- Bỏ qua vị trí cũ hơn vị trí đang có hoặc cũ hơn lượt đã nộp, ví dụ khi thiết bị gửi muộn.
INSERT INTO learning.unit_progress AS p (user_id, unit_id, language_code, status, position, saved_at)
VALUES (@user_id, @unit_id, @language_code, 'in_progress', @position, @saved_at)
ON CONFLICT (user_id, unit_id) DO UPDATE SET position = excluded.position, saved_at = excluded.saved_at, updated_at = now()
WHERE excluded.saved_at > coalesce(greatest(p.saved_at, p.finished_at), '-infinity');

-- name: FinishUnit :exec
-- Đã học xong thì không quay lại trạng thái đang học, dù lượt sau làm sai.
INSERT INTO learning.unit_progress AS p (user_id, unit_id, language_code, status, best_ratio, completed_at, finished_at)
VALUES (@user_id, @unit_id, @language_code, CASE WHEN @passed::boolean THEN 'completed' ELSE 'in_progress' END, @ratio::float8,
  CASE WHEN @passed::boolean THEN @finished_at::timestamptz END, @finished_at::timestamptz)
ON CONFLICT (user_id, unit_id) DO UPDATE SET
  status = CASE WHEN p.status = 'completed' THEN p.status ELSE excluded.status END,
  best_ratio = greatest(p.best_ratio, excluded.best_ratio),
  completed_at = coalesce(p.completed_at, excluded.completed_at),
  finished_at = greatest(p.finished_at, excluded.finished_at),
  position = CASE WHEN p.saved_at > excluded.finished_at THEN p.position END,
  saved_at = CASE WHEN p.saved_at > excluded.finished_at THEN p.saved_at END,
  updated_at = now();

-- name: GetAttempt :one
SELECT user_id, payload_hash, passed, correct_count, total_count FROM learning.attempt WHERE id = @id;

-- name: AddAttempt :exec
INSERT INTO learning.attempt (id, user_id, language_code, kind, unit_id, started_at, completed_at, active_seconds, correct_count, total_count, passed, payload_hash)
VALUES (@id, @user_id, @language_code, 'lesson', @unit_id, @started_at, @completed_at, @active_seconds, @correct_count, @total_count, @passed, @payload_hash);

-- name: AddAnswer :exec
INSERT INTO learning.attempt_answer (attempt_id, question_version_id, answer, is_correct, answered_at)
VALUES (@attempt_id, @question_version_id, @answer, @is_correct, @answered_at);

-- name: AddEvent :exec
INSERT INTO platform.learning_event (id, user_id, language_code, type, occurred_at, local_date, payload)
VALUES (@id, @user_id, @language_code, @type, @occurred_at, @local_date, @payload);
