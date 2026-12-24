-- name: ListTextUnits :many
SELECT unit_id FROM lang_zh.text_unit WHERE unit_id = ANY(@ids::uuid[]) ORDER BY ordinal;

-- name: ListSteps :many
SELECT unit_id, text_unit_id, step_type FROM lang_zh.step WHERE unit_id = ANY(@ids::uuid[]) ORDER BY ordinal;

-- name: GetDialogue :one
SELECT dialogue FROM lang_zh.text_unit WHERE unit_id = @unit_id;

-- name: ListVocab :many
SELECT item_id, simplified, pinyin, han_viet, part_of_speech, meaning_vi, audio_id FROM lang_zh.vocab WHERE item_id = ANY(@ids::uuid[]);

-- name: ListGrammar :many
SELECT item_id, pattern, word_order, contrast_vi, explanation_vi, common_mistakes FROM lang_zh.grammar_point WHERE item_id = ANY(@ids::uuid[]);

-- name: ListHanzi :many
SELECT h.item_id, h.simplified, h.meaning_vi, h.radical, h.stroke_count, h.mnemonic_vi, r.pinyin, r.han_viet,
  EXISTS (SELECT 1 FROM lang_zh.hanzi_requirement q WHERE q.hanzi_id = h.item_id AND q.skill = 'write') AS writable
FROM lang_zh.hanzi h JOIN lang_zh.hanzi_reading r ON r.hanzi_id = h.item_id AND r.is_primary
WHERE h.item_id = ANY(@ids::uuid[]);

-- name: SaveTextUnit :exec
INSERT INTO lang_zh.text_unit (unit_id, ordinal, dialogue) VALUES (@unit_id, @ordinal, @dialogue)
ON CONFLICT (unit_id) DO UPDATE SET ordinal = excluded.ordinal, dialogue = excluded.dialogue;

-- name: SaveStep :exec
INSERT INTO lang_zh.step (unit_id, text_unit_id, step_type, ordinal) VALUES (@unit_id, @text_unit_id, @step_type, @ordinal)
ON CONFLICT (unit_id) DO UPDATE SET text_unit_id = excluded.text_unit_id, step_type = excluded.step_type, ordinal = excluded.ordinal;

-- name: SaveVocab :exec
INSERT INTO lang_zh.vocab (item_id, simplified, pinyin, han_viet, part_of_speech, meaning_vi, audio_id)
VALUES (@item_id, @simplified, @pinyin, @han_viet, @part_of_speech, @meaning_vi, @audio_id)
ON CONFLICT (item_id) DO UPDATE SET simplified = excluded.simplified, pinyin = excluded.pinyin, han_viet = excluded.han_viet,
  part_of_speech = excluded.part_of_speech, meaning_vi = excluded.meaning_vi, audio_id = excluded.audio_id;

-- name: SaveGrammar :exec
INSERT INTO lang_zh.grammar_point (item_id, pattern, word_order, contrast_vi, explanation_vi, common_mistakes)
VALUES (@item_id, @pattern, @word_order, @contrast_vi, @explanation_vi, @common_mistakes)
ON CONFLICT (item_id) DO UPDATE SET pattern = excluded.pattern, word_order = excluded.word_order, contrast_vi = excluded.contrast_vi,
  explanation_vi = excluded.explanation_vi, common_mistakes = excluded.common_mistakes;

-- name: SaveHanzi :exec
INSERT INTO lang_zh.hanzi (item_id, simplified, meaning_vi, radical, stroke_count, mnemonic_vi)
VALUES (@item_id, @simplified, @meaning_vi, @radical, @stroke_count, @mnemonic_vi)
ON CONFLICT (item_id) DO UPDATE SET simplified = excluded.simplified, meaning_vi = excluded.meaning_vi, radical = excluded.radical,
  stroke_count = excluded.stroke_count, mnemonic_vi = excluded.mnemonic_vi;

-- name: ClearHanziDetails :exec
WITH r AS (DELETE FROM lang_zh.hanzi_reading WHERE hanzi_id = @hanzi_id)
DELETE FROM lang_zh.hanzi_requirement q WHERE q.hanzi_id = @hanzi_id;

-- name: AddReading :exec
INSERT INTO lang_zh.hanzi_reading (hanzi_id, pinyin, tone, han_viet, is_primary) VALUES (@hanzi_id, @pinyin, @tone, @han_viet, true);

-- name: AddRequirements :exec
INSERT INTO lang_zh.hanzi_requirement (hanzi_id, level_id, skill) SELECT @hanzi_id, @level_id, unnest(@skills::text[]);
