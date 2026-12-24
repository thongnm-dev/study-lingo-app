-- name: ListStages :many
SELECT unit_id, is_kana_stage FROM lang_ja.stage WHERE unit_id = ANY(@ids::uuid[]) ORDER BY ordinal;

-- name: ListLessons :many
-- Trong một chặng, các tuyến học xen kẽ nhau. Kiểm tra cuối cấp đứng sau cùng.
SELECT unit_id, stage_id, track FROM lang_ja.lesson WHERE unit_id = ANY(@ids::uuid[])
ORDER BY track = 'level_test', ordinal, array_position(ARRAY['script','vocabulary','grammar','skill','level_test'], track);

-- name: ListKana :many
SELECT item_id, script, symbol, romaji, group_kind, row_key, column_key, audio_id, mnemonic_vi FROM lang_ja.kana WHERE item_id = ANY(@ids::uuid[]);

-- name: ListKanaIDs :many
SELECT item_id FROM lang_ja.kana ORDER BY ordinal;

-- name: FindKana :one
SELECT item_id, script, romaji FROM lang_ja.kana WHERE symbol = @symbol;

-- name: ListKanji :many
SELECT k.item_id, k.symbol, k.meaning_vi, k.han_viet, k.radical, k.stroke_count,
  ARRAY(SELECT r.reading FROM lang_ja.kanji_reading r WHERE r.kanji_id = k.item_id AND r.type = 'on' ORDER BY r.ordinal)::text[] AS on_readings,
  ARRAY(SELECT r.reading FROM lang_ja.kanji_reading r WHERE r.kanji_id = k.item_id AND r.type = 'kun' ORDER BY r.ordinal)::text[] AS kun_readings
FROM lang_ja.kanji k WHERE k.item_id = ANY(@ids::uuid[]);

-- name: ListVocab :many
SELECT item_id, written, kana, part_of_speech, pitch_accent, han_viet, meaning_vi, audio_id FROM lang_ja.vocab WHERE item_id = ANY(@ids::uuid[]);

-- name: ListGrammar :many
SELECT item_id, pattern, meaning_vi, connection, politeness, explanation_vi, common_mistakes FROM lang_ja.grammar_point WHERE item_id = ANY(@ids::uuid[]);

-- name: SaveStage :exec
INSERT INTO lang_ja.stage (unit_id, ordinal, is_kana_stage) VALUES (@unit_id, @ordinal, @is_kana_stage)
ON CONFLICT (unit_id) DO UPDATE SET ordinal = excluded.ordinal, is_kana_stage = excluded.is_kana_stage;

-- name: SaveLesson :exec
INSERT INTO lang_ja.lesson (unit_id, stage_id, track, ordinal) VALUES (@unit_id, @stage_id, @track, @ordinal)
ON CONFLICT (unit_id) DO UPDATE SET stage_id = excluded.stage_id, track = excluded.track, ordinal = excluded.ordinal;

-- name: DescribeKana :exec
-- Bảng Kana nạp sẵn, bài học chỉ bổ sung bản thu và mẹo nhớ.
UPDATE lang_ja.kana SET audio_id = coalesce(sqlc.narg(audio_id), audio_id), mnemonic_vi = coalesce(sqlc.narg(mnemonic_vi), mnemonic_vi)
WHERE item_id = @item_id;

-- name: SaveKanji :exec
INSERT INTO lang_ja.kanji (item_id, symbol, meaning_vi, han_viet, radical, stroke_count)
VALUES (@item_id, @symbol, @meaning_vi, @han_viet, @radical, @stroke_count)
ON CONFLICT (item_id) DO UPDATE SET symbol = excluded.symbol, meaning_vi = excluded.meaning_vi, han_viet = excluded.han_viet,
  radical = excluded.radical, stroke_count = excluded.stroke_count;

-- name: ClearReadings :exec
DELETE FROM lang_ja.kanji_reading WHERE kanji_id = @kanji_id;

-- name: AddReadings :exec
INSERT INTO lang_ja.kanji_reading (kanji_id, type, reading, ordinal)
SELECT @kanji_id, @type, r.reading, r.n FROM unnest(@readings::text[]) WITH ORDINALITY AS r (reading, n);

-- name: SaveVocab :exec
INSERT INTO lang_ja.vocab (item_id, written, kana, part_of_speech, pitch_accent, han_viet, meaning_vi, audio_id)
VALUES (@item_id, @written, @kana, @part_of_speech, @pitch_accent, @han_viet, @meaning_vi, @audio_id)
ON CONFLICT (item_id) DO UPDATE SET written = excluded.written, kana = excluded.kana, part_of_speech = excluded.part_of_speech,
  pitch_accent = excluded.pitch_accent, han_viet = excluded.han_viet, meaning_vi = excluded.meaning_vi, audio_id = excluded.audio_id;

-- name: SaveGrammar :exec
INSERT INTO lang_ja.grammar_point (item_id, pattern, meaning_vi, connection, politeness, explanation_vi, common_mistakes)
VALUES (@item_id, @pattern, @meaning_vi, @connection, @politeness, @explanation_vi, @common_mistakes)
ON CONFLICT (item_id) DO UPDATE SET pattern = excluded.pattern, meaning_vi = excluded.meaning_vi, connection = excluded.connection,
  politeness = excluded.politeness, explanation_vi = excluded.explanation_vi, common_mistakes = excluded.common_mistakes;
