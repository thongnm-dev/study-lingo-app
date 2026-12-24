-- name: ListLevels :many
SELECT la.code AS language_code, la.name_vi, le.id, le.code, le.is_open FROM content.language la
JOIN content.framework f ON f.language_code = la.code AND f.is_current
JOIN content.level le ON le.framework_id = f.id
WHERE la.is_active
ORDER BY la.code, le.ordinal;

-- name: ListUnits :many
SELECT u.id, u.kind, u.slug, u.title_vi, u.intro_vi, u.est_minutes, u.pass_ratio::float8 AS pass_ratio, u.status,
  ARRAY(SELECT p.requires_unit_id FROM content.unit_prerequisite p WHERE p.unit_id = u.id ORDER BY 1)::uuid[] AS requires
FROM content.unit u
WHERE u.language_code = @language_code AND u.level_id = @level_id AND u.status = ANY(@statuses::text[]);

-- name: ListUnitItems :many
SELECT i.id, i.kind, i.slug, i.label, ui.unit_id FROM content.unit_item ui
JOIN content.item i ON i.id = ui.item_id
WHERE ui.unit_id = ANY(@unit_ids::uuid[]) AND i.status = ANY(@statuses::text[])
ORDER BY array_position(@unit_ids::uuid[], ui.unit_id), ui.ordinal;

-- name: ListItems :many
SELECT i.id, i.kind, i.slug, i.label FROM content.item i
WHERE i.language_code = @language_code AND i.id = ANY(@ids::uuid[]) AND i.status = ANY(@statuses::text[]);

-- name: ListExamples :many
SELECT e.item_id, e.text, coalesce(e.annotation->>'pinyin', '')::text AS pinyin, e.translation_vi, coalesce(a.storage_key, '')::text AS audio
FROM content.example e LEFT JOIN content.asset a ON a.id = e.audio_asset_id
WHERE e.item_id = ANY(@item_ids::uuid[])
ORDER BY e.item_id, e.ordinal;

-- name: ListQuestions :many
-- Trả cả bản đã thu hồi để chấm được lượt học bắt đầu trước khi câu hỏi được sửa.
SELECT v.id, q.id AS question_id, q.slug, uq.stage, q.skill, q.type, v.prompt, v.answer_key, v.explanation_vi, v.status,
  ARRAY(SELECT iq.item_id FROM content.item_question iq WHERE iq.question_id = q.id ORDER BY 1)::uuid[] AS items
FROM content.unit_question uq
JOIN content.question q ON q.id = uq.question_id
JOIN content.question_version v ON v.question_id = q.id
WHERE uq.unit_id = @unit_id
ORDER BY array_position(ARRAY['practice','quiz','level_test'], uq.stage), uq.ordinal, v.revision;

-- name: ListItemQuestions :many
SELECT v.id, q.id AS question_id, q.slug, uq.stage, q.skill, q.type, v.prompt, v.answer_key, v.explanation_vi, v.status
FROM content.item_question iq
JOIN content.question q ON q.id = iq.question_id
JOIN content.unit_question uq ON uq.question_id = q.id
JOIN content.question_version v ON v.question_id = q.id
WHERE iq.item_id = @item_id AND v.status = ANY(@statuses::text[])
ORDER BY array_position(ARRAY['practice','quiz','level_test'], uq.stage), uq.ordinal;

-- name: ListAssets :many
SELECT id, storage_key FROM content.asset WHERE id = ANY(@ids::uuid[]);

-- name: SaveAsset :one
INSERT INTO content.asset (kind, storage_key, mime_type, checksum, license)
VALUES ('audio', @storage_key, @mime_type, @checksum, @license)
ON CONFLICT (storage_key) DO UPDATE SET license = excluded.license
RETURNING id;

-- name: SaveUnit :one
-- Không trả dòng nào nếu bản nháp định đè lên bài đã phát hành.
INSERT INTO content.unit AS u (language_code, level_id, kind, slug, title_vi, intro_vi, est_minutes, pass_ratio, status, author_name, reviewer_name, published_at)
VALUES (@language_code, @level_id, @kind, @slug, @title_vi, @intro_vi, @est_minutes, @pass_ratio::float8, @status, @author_name, @reviewer_name,
  CASE WHEN @status = 'published' THEN now() END)
ON CONFLICT (language_code, slug) DO UPDATE SET
  level_id = excluded.level_id, title_vi = excluded.title_vi, intro_vi = excluded.intro_vi, est_minutes = excluded.est_minutes,
  pass_ratio = excluded.pass_ratio, status = excluded.status, author_name = excluded.author_name, reviewer_name = excluded.reviewer_name,
  published_at = coalesce(u.published_at, excluded.published_at)
WHERE u.kind = excluded.kind AND NOT (u.status = 'published' AND excluded.status <> 'published')
RETURNING u.id;

-- name: FindUnit :one
SELECT id, kind, status FROM content.unit WHERE language_code = @language_code AND slug = @slug;

-- name: ClearPrerequisites :exec
DELETE FROM content.unit_prerequisite WHERE unit_id = @unit_id;

-- name: AddPrerequisite :exec
INSERT INTO content.unit_prerequisite (unit_id, requires_unit_id, language_code)
VALUES (@unit_id, @requires_unit_id, @language_code) ON CONFLICT DO NOTHING;

-- name: HasPrerequisiteCycle :one
WITH RECURSIVE need (id) AS (
  SELECT p.requires_unit_id FROM content.unit_prerequisite p WHERE p.unit_id = @unit_id
  UNION
  SELECT p.requires_unit_id FROM content.unit_prerequisite p JOIN need n ON p.unit_id = n.id
)
SELECT (@unit_id::uuid IN (SELECT id FROM need))::boolean AS found;

-- name: ClearUnitItems :exec
DELETE FROM content.unit_item WHERE unit_id = @unit_id;

-- name: SaveItem :one
INSERT INTO content.item (language_code, kind, level_id, slug, label, status)
VALUES (@language_code, @kind, @level_id, @slug, @label, @status)
ON CONFLICT (language_code, kind, slug) DO UPDATE SET level_id = excluded.level_id, label = excluded.label, status = excluded.status
RETURNING id;

-- name: ItemUsedElsewhere :one
SELECT EXISTS (SELECT 1 FROM content.unit_item WHERE item_id = @item_id AND unit_id <> @unit_id) AS used;

-- name: AddUnitItem :exec
INSERT INTO content.unit_item (unit_id, item_id, language_code, ordinal) VALUES (@unit_id, @item_id, @language_code, @ordinal);

-- name: ClearExamples :exec
DELETE FROM content.example WHERE item_id = @item_id;

-- name: AddExample :exec
INSERT INTO content.example (item_id, ordinal, text, annotation, translation_vi, audio_asset_id)
VALUES (@item_id, @ordinal, @text, @annotation, @translation_vi, @audio_asset_id);

-- name: ClearUnitQuestions :exec
DELETE FROM content.unit_question WHERE unit_id = @unit_id;

-- name: SaveQuestion :one
INSERT INTO content.question (language_code, slug, skill, type) VALUES (@language_code, @slug, @skill, @type)
ON CONFLICT (language_code, slug) DO UPDATE SET skill = excluded.skill, type = excluded.type
RETURNING id;

-- name: AddUnitQuestion :exec
INSERT INTO content.unit_question (unit_id, question_id, stage, ordinal) VALUES (@unit_id, @question_id, @stage, @ordinal);

-- name: ClearQuestionItems :exec
DELETE FROM content.item_question WHERE question_id = @question_id;

-- name: AddQuestionItem :exec
INSERT INTO content.item_question (item_id, question_id) VALUES (@item_id, @question_id) ON CONFLICT DO NOTHING;

-- name: KeepQuestionVersion :execrows
-- Nội dung không đổi thì giữ bản cũ, chỉ đổi trạng thái.
UPDATE content.question_version SET status = @status
WHERE question_id = @question_id AND status <> 'retired' AND prompt = @prompt AND answer_key = @answer_key
  AND explanation_vi IS NOT DISTINCT FROM @explanation_vi;

-- name: RetireQuestionVersions :exec
UPDATE content.question_version SET status = 'retired' WHERE question_id = @question_id;

-- name: AddQuestionVersion :exec
INSERT INTO content.question_version (question_id, revision, prompt, answer_key, explanation_vi, status)
VALUES (@question_id, (SELECT coalesce(max(v.revision), 0) + 1 FROM content.question_version v WHERE v.question_id = @question_id),
  @prompt, @answer_key, @explanation_vi, @status);
