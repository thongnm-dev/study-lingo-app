-- Lõi học: bài học, mục học, câu hỏi, cấu trúc riêng của ba ngôn ngữ và tiến độ.

CREATE TABLE content.asset (
  id          uuid PRIMARY KEY DEFAULT uuidv7(),
  kind        text NOT NULL CHECK (kind IN ('audio','image','stroke_data')),
  storage_key text NOT NULL UNIQUE,
  mime_type   text NOT NULL,
  checksum    text NOT NULL,
  duration_ms integer,
  license     text NOT NULL,
  attribution text,
  source_url  text
);

-- Mọi thứ nằm trên lộ trình.
CREATE TABLE content.unit (
  id            uuid PRIMARY KEY DEFAULT uuidv7(),
  language_code text NOT NULL REFERENCES content.language,
  level_id      uuid NOT NULL,
  kind          text NOT NULL,
  slug          text NOT NULL,
  title_vi      text NOT NULL,
  -- Mục tiêu của bài, hoặc lời dẫn của bước.
  intro_vi      text NOT NULL,
  est_minutes   smallint,
  pass_ratio    numeric(4,3) NOT NULL DEFAULT 0.800 CHECK (pass_ratio BETWEEN 0 AND 1),
  status        text NOT NULL DEFAULT 'draft' CHECK (status IN ('draft','in_review','published','retired')),
  -- Tên ghi trong tệp bài học. Trang quản trị ở P1 sẽ gắn với tài khoản.
  author_name   text NOT NULL,
  reviewer_name text,
  published_at  timestamptz,
  FOREIGN KEY (level_id, language_code) REFERENCES content.level (id, language_code),
  UNIQUE (language_code, slug),
  UNIQUE (id, language_code, kind),
  UNIQUE (id, language_code),
  CHECK (reviewer_name IS NULL OR reviewer_name <> author_name)
);
CREATE INDEX unit_level_idx ON content.unit (level_id);

CREATE TABLE content.unit_prerequisite (
  unit_id          uuid NOT NULL,
  requires_unit_id uuid NOT NULL,
  language_code    text NOT NULL,
  PRIMARY KEY (unit_id, requires_unit_id),
  FOREIGN KEY (unit_id, language_code) REFERENCES content.unit (id, language_code) ON DELETE CASCADE,
  FOREIGN KEY (requires_unit_id, language_code) REFERENCES content.unit (id, language_code) ON DELETE CASCADE,
  CHECK (unit_id <> requires_unit_id)
);
CREATE INDEX unit_prerequisite_reverse_idx ON content.unit_prerequisite (requires_unit_id);

-- Mọi thứ có thể học và ôn.
CREATE TABLE content.item (
  id            uuid PRIMARY KEY DEFAULT uuidv7(),
  language_code text NOT NULL REFERENCES content.language,
  kind          text NOT NULL,
  level_id      uuid NOT NULL,
  slug          text NOT NULL,
  label         text NOT NULL,
  status        text NOT NULL DEFAULT 'draft' CHECK (status IN ('draft','in_review','published','retired')),
  FOREIGN KEY (level_id, language_code) REFERENCES content.level (id, language_code),
  UNIQUE (language_code, kind, slug),
  UNIQUE (id, language_code, kind),
  UNIQUE (id, language_code)
);
CREATE INDEX item_level_kind_idx ON content.item (level_id, kind) WHERE status = 'published';

CREATE TABLE content.unit_item (
  unit_id       uuid NOT NULL,
  item_id       uuid NOT NULL,
  language_code text NOT NULL,
  ordinal       smallint NOT NULL,
  PRIMARY KEY (unit_id, item_id),
  FOREIGN KEY (unit_id, language_code) REFERENCES content.unit (id, language_code) ON DELETE CASCADE,
  FOREIGN KEY (item_id, language_code) REFERENCES content.item (id, language_code) ON DELETE CASCADE
);
CREATE INDEX unit_item_item_idx ON content.unit_item (item_id);

CREATE TABLE content.example (
  id             uuid PRIMARY KEY DEFAULT uuidv7(),
  item_id        uuid NOT NULL REFERENCES content.item ON DELETE CASCADE,
  ordinal        smallint NOT NULL,
  text           text NOT NULL,
  annotation     jsonb,
  translation_vi text NOT NULL,
  audio_asset_id uuid REFERENCES content.asset,
  UNIQUE (item_id, ordinal)
);

CREATE TABLE content.question (
  id            uuid PRIMARY KEY DEFAULT uuidv7(),
  language_code text NOT NULL REFERENCES content.language,
  -- Slug của bài kèm mã câu trong tệp, để nhập lại tìm đúng câu cũ.
  slug          text NOT NULL,
  skill         text NOT NULL CHECK (skill IN ('listening','speaking','reading','writing','grammar','vocabulary','script','sound')),
  type          text NOT NULL,
  UNIQUE (language_code, slug),
  UNIQUE (id, language_code)
);

-- Nội dung của một bản là bất biến. Sửa câu hỏi thì tạo bản mới và thu hồi bản cũ.
CREATE TABLE content.question_version (
  id             uuid PRIMARY KEY DEFAULT uuidv7(),
  question_id    uuid NOT NULL REFERENCES content.question ON DELETE CASCADE,
  revision       integer NOT NULL,
  prompt         jsonb NOT NULL,
  answer_key     jsonb NOT NULL,
  explanation_vi text,
  status         text NOT NULL DEFAULT 'draft' CHECK (status IN ('draft','in_review','published','retired')),
  UNIQUE (question_id, revision)
);
CREATE UNIQUE INDEX question_version_current_key ON content.question_version (question_id) WHERE status <> 'retired';

CREATE TABLE content.unit_question (
  unit_id     uuid NOT NULL REFERENCES content.unit ON DELETE CASCADE,
  question_id uuid NOT NULL REFERENCES content.question ON DELETE CASCADE,
  stage       text NOT NULL DEFAULT 'practice' CHECK (stage IN ('practice','quiz','level_test')),
  ordinal     smallint NOT NULL,
  PRIMARY KEY (unit_id, question_id),
  UNIQUE (unit_id, stage, ordinal)
);
CREATE INDEX unit_question_question_idx ON content.unit_question (question_id);

CREATE TABLE content.item_question (
  item_id     uuid NOT NULL REFERENCES content.item ON DELETE CASCADE,
  question_id uuid NOT NULL REFERENCES content.question ON DELETE CASCADE,
  PRIMARY KEY (item_id, question_id)
);
CREATE INDEX item_question_question_idx ON content.item_question (question_id);

-- Tiếng Anh: chương và bài.
CREATE TABLE lang_en.chapter (
  unit_id       uuid PRIMARY KEY,
  language_code text NOT NULL DEFAULT 'en' CHECK (language_code = 'en'),
  kind          text NOT NULL DEFAULT 'en_chapter' CHECK (kind = 'en_chapter'),
  ordinal       smallint NOT NULL,
  FOREIGN KEY (unit_id, language_code, kind) REFERENCES content.unit (id, language_code, kind) ON DELETE CASCADE
);

CREATE TABLE lang_en.lesson (
  unit_id       uuid PRIMARY KEY,
  language_code text NOT NULL DEFAULT 'en' CHECK (language_code = 'en'),
  kind          text NOT NULL DEFAULT 'en_lesson' CHECK (kind = 'en_lesson'),
  chapter_id    uuid NOT NULL REFERENCES lang_en.chapter,
  ordinal       smallint NOT NULL,
  lesson_type   text NOT NULL CHECK (lesson_type IN ('vocabulary','grammar','listening','speaking','reading','writing','level_test')),
  FOREIGN KEY (unit_id, language_code, kind) REFERENCES content.unit (id, language_code, kind) ON DELETE CASCADE,
  UNIQUE (chapter_id, ordinal) DEFERRABLE INITIALLY DEFERRED
);

CREATE TABLE lang_en.vocab (
  item_id        uuid PRIMARY KEY,
  language_code  text NOT NULL DEFAULT 'en' CHECK (language_code = 'en'),
  kind           text NOT NULL DEFAULT 'en_vocab' CHECK (kind = 'en_vocab'),
  headword       text NOT NULL,
  part_of_speech text NOT NULL,
  ipa_us         text NOT NULL,
  ipa_uk         text,
  meaning_vi     text NOT NULL,
  audio_us_id    uuid REFERENCES content.asset,
  FOREIGN KEY (item_id, language_code, kind) REFERENCES content.item (id, language_code, kind) ON DELETE CASCADE
);

CREATE TABLE lang_en.grammar_point (
  item_id         uuid PRIMARY KEY,
  language_code   text NOT NULL DEFAULT 'en' CHECK (language_code = 'en'),
  kind            text NOT NULL DEFAULT 'en_grammar' CHECK (kind = 'en_grammar'),
  category        text NOT NULL,
  formula         jsonb NOT NULL,
  usage_vi        text NOT NULL,
  explanation_vi  text NOT NULL,
  common_mistakes jsonb NOT NULL DEFAULT '[]',
  FOREIGN KEY (item_id, language_code, kind) REFERENCES content.item (id, language_code, kind) ON DELETE CASCADE
);

-- Tiếng Nhật: chặng và bài theo tuyến.
CREATE TABLE lang_ja.stage (
  unit_id       uuid PRIMARY KEY,
  language_code text NOT NULL DEFAULT 'ja' CHECK (language_code = 'ja'),
  kind          text NOT NULL DEFAULT 'ja_stage' CHECK (kind = 'ja_stage'),
  ordinal       smallint NOT NULL,
  is_kana_stage boolean NOT NULL DEFAULT false,
  FOREIGN KEY (unit_id, language_code, kind) REFERENCES content.unit (id, language_code, kind) ON DELETE CASCADE
);

CREATE TABLE lang_ja.lesson (
  unit_id       uuid PRIMARY KEY,
  language_code text NOT NULL DEFAULT 'ja' CHECK (language_code = 'ja'),
  kind          text NOT NULL DEFAULT 'ja_lesson' CHECK (kind = 'ja_lesson'),
  stage_id      uuid NOT NULL REFERENCES lang_ja.stage,
  track         text NOT NULL CHECK (track IN ('script','vocabulary','grammar','skill','level_test')),
  ordinal       smallint NOT NULL,
  FOREIGN KEY (unit_id, language_code, kind) REFERENCES content.unit (id, language_code, kind) ON DELETE CASCADE,
  UNIQUE (stage_id, track, ordinal) DEFERRABLE INITIALLY DEFERRED
);

CREATE TABLE lang_ja.kana (
  item_id       uuid PRIMARY KEY,
  language_code text NOT NULL DEFAULT 'ja' CHECK (language_code = 'ja'),
  kind          text NOT NULL DEFAULT 'ja_kana' CHECK (kind = 'ja_kana'),
  script        text NOT NULL CHECK (script IN ('hiragana','katakana')),
  symbol        text NOT NULL UNIQUE,
  romaji        text NOT NULL,
  audio_id      uuid REFERENCES content.asset,
  mnemonic_vi   text,
  FOREIGN KEY (item_id, language_code, kind) REFERENCES content.item (id, language_code, kind) ON DELETE CASCADE
);

CREATE TABLE lang_ja.kanji (
  item_id       uuid PRIMARY KEY,
  language_code text NOT NULL DEFAULT 'ja' CHECK (language_code = 'ja'),
  kind          text NOT NULL DEFAULT 'ja_kanji' CHECK (kind = 'ja_kanji'),
  symbol        text NOT NULL UNIQUE,
  meaning_vi    text NOT NULL,
  han_viet      text NOT NULL,
  radical       text NOT NULL,
  stroke_count  smallint NOT NULL CHECK (stroke_count > 0),
  FOREIGN KEY (item_id, language_code, kind) REFERENCES content.item (id, language_code, kind) ON DELETE CASCADE
);

CREATE TABLE lang_ja.kanji_reading (
  kanji_id uuid NOT NULL REFERENCES lang_ja.kanji ON DELETE CASCADE,
  type     text NOT NULL CHECK (type IN ('on','kun')),
  reading  text NOT NULL,
  ordinal  smallint NOT NULL,
  PRIMARY KEY (kanji_id, type, reading)
);

CREATE TABLE lang_ja.vocab (
  item_id        uuid PRIMARY KEY,
  language_code  text NOT NULL DEFAULT 'ja' CHECK (language_code = 'ja'),
  kind           text NOT NULL DEFAULT 'ja_vocab' CHECK (kind = 'ja_vocab'),
  written        text NOT NULL,
  kana           text NOT NULL,
  part_of_speech text NOT NULL,
  pitch_accent   smallint,
  han_viet       text,
  meaning_vi     text NOT NULL,
  audio_id       uuid REFERENCES content.asset,
  FOREIGN KEY (item_id, language_code, kind) REFERENCES content.item (id, language_code, kind) ON DELETE CASCADE
);

CREATE TABLE lang_ja.grammar_point (
  item_id         uuid PRIMARY KEY,
  language_code   text NOT NULL DEFAULT 'ja' CHECK (language_code = 'ja'),
  kind            text NOT NULL DEFAULT 'ja_grammar' CHECK (kind = 'ja_grammar'),
  pattern         text NOT NULL,
  meaning_vi      text NOT NULL,
  connection      jsonb NOT NULL,
  politeness      text NOT NULL CHECK (politeness IN ('plain','polite','honorific','humble')),
  explanation_vi  text NOT NULL,
  common_mistakes jsonb NOT NULL DEFAULT '[]',
  FOREIGN KEY (item_id, language_code, kind) REFERENCES content.item (id, language_code, kind) ON DELETE CASCADE
);

-- Tiếng Trung: bài khóa và năm bước.
CREATE TABLE lang_zh.text_unit (
  unit_id       uuid PRIMARY KEY,
  language_code text NOT NULL DEFAULT 'zh' CHECK (language_code = 'zh'),
  kind          text NOT NULL DEFAULT 'zh_text_unit' CHECK (kind = 'zh_text_unit'),
  ordinal       smallint NOT NULL,
  dialogue      jsonb NOT NULL,
  FOREIGN KEY (unit_id, language_code, kind) REFERENCES content.unit (id, language_code, kind) ON DELETE CASCADE
);

CREATE TABLE lang_zh.step (
  unit_id       uuid PRIMARY KEY,
  language_code text NOT NULL DEFAULT 'zh' CHECK (language_code = 'zh'),
  kind          text NOT NULL DEFAULT 'zh_step' CHECK (kind = 'zh_step'),
  text_unit_id  uuid NOT NULL REFERENCES lang_zh.text_unit,
  step_type     text NOT NULL CHECK (step_type IN ('listen','words','patterns','hanzi','retell','level_test')),
  ordinal       smallint NOT NULL,
  FOREIGN KEY (unit_id, language_code, kind) REFERENCES content.unit (id, language_code, kind) ON DELETE CASCADE,
  UNIQUE (text_unit_id, ordinal) DEFERRABLE INITIALLY DEFERRED
);

CREATE TABLE lang_zh.hanzi (
  item_id       uuid PRIMARY KEY,
  language_code text NOT NULL DEFAULT 'zh' CHECK (language_code = 'zh'),
  kind          text NOT NULL DEFAULT 'zh_hanzi' CHECK (kind = 'zh_hanzi'),
  simplified    text NOT NULL UNIQUE,
  meaning_vi    text NOT NULL,
  radical       text NOT NULL,
  stroke_count  smallint NOT NULL CHECK (stroke_count > 0),
  mnemonic_vi   text,
  FOREIGN KEY (item_id, language_code, kind) REFERENCES content.item (id, language_code, kind) ON DELETE CASCADE
);

CREATE TABLE lang_zh.hanzi_reading (
  hanzi_id   uuid NOT NULL REFERENCES lang_zh.hanzi ON DELETE CASCADE,
  pinyin     text NOT NULL,
  tone       smallint NOT NULL CHECK (tone BETWEEN 1 AND 5),
  han_viet   text NOT NULL,
  is_primary boolean NOT NULL DEFAULT false,
  PRIMARY KEY (hanzi_id, pinyin, tone)
);
CREATE UNIQUE INDEX hanzi_reading_primary_key ON lang_zh.hanzi_reading (hanzi_id) WHERE is_primary;

-- Một chữ có thể cần nhận đọc ở cấp này và viết tay ở cấp khác.
CREATE TABLE lang_zh.hanzi_requirement (
  hanzi_id uuid NOT NULL REFERENCES lang_zh.hanzi ON DELETE CASCADE,
  level_id uuid NOT NULL REFERENCES content.level,
  skill    text NOT NULL CHECK (skill IN ('read','write')),
  PRIMARY KEY (hanzi_id, level_id, skill)
);

CREATE TABLE lang_zh.vocab (
  item_id        uuid PRIMARY KEY,
  language_code  text NOT NULL DEFAULT 'zh' CHECK (language_code = 'zh'),
  kind           text NOT NULL DEFAULT 'zh_vocab' CHECK (kind = 'zh_vocab'),
  simplified     text NOT NULL,
  pinyin         text NOT NULL,
  han_viet       text NOT NULL,
  part_of_speech text NOT NULL,
  meaning_vi     text NOT NULL,
  audio_id       uuid REFERENCES content.asset,
  FOREIGN KEY (item_id, language_code, kind) REFERENCES content.item (id, language_code, kind) ON DELETE CASCADE
);

CREATE TABLE lang_zh.grammar_point (
  item_id         uuid PRIMARY KEY,
  language_code   text NOT NULL DEFAULT 'zh' CHECK (language_code = 'zh'),
  kind            text NOT NULL DEFAULT 'zh_grammar' CHECK (kind = 'zh_grammar'),
  pattern         text NOT NULL,
  word_order      jsonb NOT NULL,
  contrast_vi     text,
  explanation_vi  text NOT NULL,
  common_mistakes jsonb NOT NULL DEFAULT '[]',
  FOREIGN KEY (item_id, language_code, kind) REFERENCES content.item (id, language_code, kind) ON DELETE CASCADE
);

-- Tiến độ. Không có dòng nghĩa là chưa học; trạng thái khóa được tính khi đọc.
CREATE TABLE learning.unit_progress (
  user_id       uuid NOT NULL,
  unit_id       uuid NOT NULL,
  language_code text NOT NULL,
  status        text NOT NULL CHECK (status IN ('in_progress','completed')),
  -- Vị trí đang học dở và lúc thiết bị lưu. Xóa khi học xong một lượt.
  position      jsonb,
  saved_at      timestamptz,
  best_ratio    numeric(4,3),
  -- Lần đầu đạt, và lúc kết thúc lượt gần nhất dù đạt hay không.
  completed_at  timestamptz,
  finished_at   timestamptz,
  updated_at    timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (user_id, unit_id),
  FOREIGN KEY (user_id, language_code) REFERENCES learning.enrollment (user_id, language_code) ON DELETE CASCADE,
  FOREIGN KEY (unit_id, language_code) REFERENCES content.unit (id, language_code)
);
CREATE INDEX unit_progress_resume_idx ON learning.unit_progress (user_id, language_code, updated_at DESC);

-- id do thiết bị tạo, nên gửi lại không sinh lượt mới.
CREATE TABLE learning.attempt (
  id             uuid PRIMARY KEY,
  user_id        uuid NOT NULL,
  language_code  text NOT NULL,
  kind           text NOT NULL CHECK (kind IN ('lesson','quiz','review','skill','handwriting','tone','placement')),
  unit_id        uuid REFERENCES content.unit,
  started_at     timestamptz NOT NULL,
  completed_at   timestamptz NOT NULL,
  active_seconds integer NOT NULL DEFAULT 0 CHECK (active_seconds >= 0),
  correct_count  smallint NOT NULL,
  total_count    smallint NOT NULL,
  passed         boolean NOT NULL,
  -- Nhận ra trường hợp cùng id nhưng nội dung khác.
  payload_hash   bytea NOT NULL,
  received_at    timestamptz NOT NULL DEFAULT now(),
  FOREIGN KEY (user_id, language_code) REFERENCES learning.enrollment (user_id, language_code) ON DELETE CASCADE,
  CHECK (correct_count <= total_count)
);
CREATE INDEX attempt_history_idx ON learning.attempt (user_id, unit_id, completed_at DESC);

CREATE TABLE learning.attempt_answer (
  attempt_id          uuid NOT NULL REFERENCES learning.attempt ON DELETE CASCADE,
  question_version_id uuid NOT NULL REFERENCES content.question_version,
  answer              jsonb NOT NULL,
  -- NULL là câu tự đánh giá.
  is_correct          boolean,
  answered_at         timestamptz NOT NULL,
  PRIMARY KEY (attempt_id, question_version_id)
);

-- Sự kiện ghi cùng giao dịch với kết quả. Gamification đọc từ đây ở đợt M7.
CREATE SCHEMA platform;
CREATE TABLE platform.learning_event (
  id            uuid PRIMARY KEY,
  user_id       uuid NOT NULL REFERENCES identity.user_account ON DELETE CASCADE,
  language_code text NOT NULL REFERENCES content.language,
  type          text NOT NULL,
  occurred_at   timestamptz NOT NULL,
  local_date    date NOT NULL,
  payload       jsonb NOT NULL,
  processed_at  timestamptz
);
CREATE INDEX learning_event_user_idx ON platform.learning_event (user_id);
CREATE INDEX learning_event_pending_idx ON platform.learning_event (occurred_at) WHERE processed_at IS NULL;
