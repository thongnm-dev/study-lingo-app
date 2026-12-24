DROP SCHEMA platform CASCADE;
DROP TABLE learning.attempt_answer, learning.attempt, learning.unit_progress;
DROP TABLE lang_zh.grammar_point, lang_zh.vocab, lang_zh.hanzi_requirement, lang_zh.hanzi_reading, lang_zh.hanzi, lang_zh.step, lang_zh.text_unit;
DROP TABLE lang_ja.grammar_point, lang_ja.vocab, lang_ja.kanji_reading, lang_ja.kanji, lang_ja.kana, lang_ja.lesson, lang_ja.stage;
DROP TABLE lang_en.grammar_point, lang_en.vocab, lang_en.lesson, lang_en.chapter;
DROP TABLE content.item_question, content.unit_question, content.question_version, content.question,
  content.example, content.unit_item, content.item, content.unit_prerequisite, content.unit, content.asset;
