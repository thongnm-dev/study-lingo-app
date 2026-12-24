-- Ôn ngắt quãng: mỗi người có một thẻ cho mỗi từ hoặc mẫu câu.

CREATE TABLE learning.review_card (
  id               uuid PRIMARY KEY DEFAULT uuidv7(),
  user_id          uuid NOT NULL,
  item_id          uuid NOT NULL,
  language_code    text NOT NULL,
  -- Trí nhớ theo FSRS. NULL là thẻ chưa ôn lần nào.
  stability        double precision,
  difficulty       double precision,
  due_at           timestamptz NOT NULL,
  last_reviewed_at timestamptz,
  created_at       timestamptz NOT NULL DEFAULT now(),
  UNIQUE (user_id, item_id),
  FOREIGN KEY (user_id, language_code) REFERENCES learning.enrollment (user_id, language_code) ON DELETE CASCADE,
  FOREIGN KEY (item_id, language_code) REFERENCES content.item (id, language_code),
  CHECK ((stability IS NULL) = (last_reviewed_at IS NULL) AND (difficulty IS NULL) = (last_reviewed_at IS NULL))
);
CREATE INDEX review_card_due_idx ON learning.review_card (user_id, language_code, due_at);

-- id do thiết bị tạo, nên gửi lại không tính hai lần.
CREATE TABLE learning.review_log (
  id          uuid PRIMARY KEY,
  card_id     uuid NOT NULL REFERENCES learning.review_card ON DELETE CASCADE,
  rating      smallint NOT NULL CHECK (rating BETWEEN 1 AND 4),
  reviewed_at timestamptz NOT NULL,
  used_hint   boolean NOT NULL
);
CREATE INDEX review_log_card_idx ON learning.review_log (card_id, reviewed_at);
