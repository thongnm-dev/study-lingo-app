-- name: ListChapters :many
SELECT unit_id FROM lang_en.chapter WHERE unit_id = ANY(@ids::uuid[]) ORDER BY ordinal;

-- name: ListLessons :many
SELECT unit_id, chapter_id, lesson_type FROM lang_en.lesson WHERE unit_id = ANY(@ids::uuid[]) ORDER BY ordinal;

-- name: ListVocab :many
SELECT item_id, headword, part_of_speech, ipa_us, ipa_uk, meaning_vi, audio_us_id FROM lang_en.vocab WHERE item_id = ANY(@ids::uuid[]);

-- name: ListGrammar :many
SELECT item_id, formula, usage_vi, explanation_vi, common_mistakes FROM lang_en.grammar_point WHERE item_id = ANY(@ids::uuid[]);

-- name: SaveChapter :exec
INSERT INTO lang_en.chapter (unit_id, ordinal) VALUES (@unit_id, @ordinal)
ON CONFLICT (unit_id) DO UPDATE SET ordinal = excluded.ordinal;

-- name: SaveLesson :exec
INSERT INTO lang_en.lesson (unit_id, chapter_id, ordinal, lesson_type) VALUES (@unit_id, @chapter_id, @ordinal, @lesson_type)
ON CONFLICT (unit_id) DO UPDATE SET chapter_id = excluded.chapter_id, ordinal = excluded.ordinal, lesson_type = excluded.lesson_type;

-- name: SaveVocab :exec
INSERT INTO lang_en.vocab (item_id, headword, part_of_speech, ipa_us, ipa_uk, meaning_vi, audio_us_id)
VALUES (@item_id, @headword, @part_of_speech, @ipa_us, @ipa_uk, @meaning_vi, @audio_us_id)
ON CONFLICT (item_id) DO UPDATE SET headword = excluded.headword, part_of_speech = excluded.part_of_speech, ipa_us = excluded.ipa_us,
  ipa_uk = excluded.ipa_uk, meaning_vi = excluded.meaning_vi, audio_us_id = excluded.audio_us_id;

-- name: SaveGrammar :exec
INSERT INTO lang_en.grammar_point (item_id, category, formula, usage_vi, explanation_vi, common_mistakes)
VALUES (@item_id, @category, @formula, @usage_vi, @explanation_vi, @common_mistakes)
ON CONFLICT (item_id) DO UPDATE SET category = excluded.category, formula = excluded.formula, usage_vi = excluded.usage_vi,
  explanation_vi = excluded.explanation_vi, common_mistakes = excluded.common_mistakes;
