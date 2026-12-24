-- Danh sách thiết bị cần biết phiên tạo lúc nào và còn dùng không.
ALTER TABLE identity.session
  ADD COLUMN created_at   timestamptz NOT NULL DEFAULT now(),
  ADD COLUMN last_seen_at timestamptz NOT NULL DEFAULT now();

CREATE TABLE content.language (
  code      text PRIMARY KEY,
  name_vi   text NOT NULL,
  is_active boolean NOT NULL DEFAULT false
);

CREATE TABLE content.framework (
  id            uuid PRIMARY KEY DEFAULT uuidv7(),
  language_code text NOT NULL REFERENCES content.language,
  code          text NOT NULL,
  version       text NOT NULL,
  source_url    text,
  is_current    boolean NOT NULL DEFAULT false,
  UNIQUE (language_code, code, version),
  UNIQUE (id, language_code)
);
CREATE UNIQUE INDEX framework_current_key ON content.framework (language_code, code) WHERE is_current;

CREATE TABLE content.level (
  id            uuid PRIMARY KEY DEFAULT uuidv7(),
  framework_id  uuid NOT NULL,
  language_code text NOT NULL,
  code          text NOT NULL,
  ordinal       smallint NOT NULL,
  exam_group    text,
  -- Cấp đã mở cho người học chọn. MVP chỉ mở cấp đầu của mỗi ngôn ngữ.
  is_open       boolean NOT NULL DEFAULT false,
  FOREIGN KEY (framework_id, language_code) REFERENCES content.framework (id, language_code),
  UNIQUE (framework_id, code),
  UNIQUE (framework_id, ordinal),
  UNIQUE (id, language_code)
);

INSERT INTO content.language (code, name_vi, is_active)
VALUES ('en', 'Tiếng Anh', true), ('ja', 'Tiếng Nhật', true), ('zh', 'Tiếng Trung', true);

INSERT INTO content.framework (language_code, code, version, is_current)
VALUES ('en', 'CEFR', '2020', true), ('ja', 'JLPT', '2010', true), ('zh', 'HSK', '3.0', true);

INSERT INTO content.level (framework_id, language_code, code, ordinal, exam_group, is_open)
SELECT f.id, f.language_code, l.code, l.ordinal, l.exam_group, l.ordinal = 1
FROM content.framework f
JOIN (VALUES
  ('en', 'A1', 1, 'A'), ('en', 'A2', 2, 'A'), ('en', 'B1', 3, 'B'), ('en', 'B2', 4, 'B'), ('en', 'C1', 5, 'C'), ('en', 'C2', 6, 'C'),
  ('ja', 'N5', 1, NULL), ('ja', 'N4', 2, NULL), ('ja', 'N3', 3, NULL), ('ja', 'N2', 4, NULL), ('ja', 'N1', 5, NULL),
  ('zh', 'HSK 1', 1, NULL), ('zh', 'HSK 2', 2, NULL), ('zh', 'HSK 3', 3, NULL), ('zh', 'HSK 4', 4, NULL), ('zh', 'HSK 5', 5, NULL), ('zh', 'HSK 6', 6, NULL)
) AS l (language_code, code, ordinal, exam_group) ON l.language_code = f.language_code;

CREATE TABLE learning.enrollment (
  user_id          uuid NOT NULL REFERENCES identity.user_account ON DELETE CASCADE,
  language_code    text NOT NULL REFERENCES content.language,
  current_level_id uuid NOT NULL,
  reason           text CHECK (reason IN ('travel','work','exam','hobby')),
  daily_minutes    smallint NOT NULL DEFAULT 10 CHECK (daily_minutes BETWEEN 5 AND 240),
  settings         jsonb NOT NULL DEFAULT '{}',
  is_hidden        boolean NOT NULL DEFAULT false,
  last_opened_at   timestamptz,
  created_at       timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (user_id, language_code),
  FOREIGN KEY (current_level_id, language_code) REFERENCES content.level (id, language_code)
);
