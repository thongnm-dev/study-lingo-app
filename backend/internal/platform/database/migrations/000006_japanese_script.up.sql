-- Chữ viết tiếng Nhật: bảng Kana đầy đủ, thẻ ôn đọc và viết riêng, kết quả viết tay.

ALTER TABLE lang_ja.kana
  ADD COLUMN group_kind text CHECK (group_kind IN ('basic','voiced','combo','loanword')),
  -- Vị trí trên bảng: hàng theo chữ đầu hàng, cột theo nguyên âm.
  ADD COLUMN row_key    text,
  ADD COLUMN column_key text CHECK (column_key IN ('a','i','u','e','o')),
  ADD COLUMN ordinal    smallint;

-- Kana là dữ liệu tra cứu cố định nên nạp sẵn. Âm cho từ ngoại lai theo bảng 1 của 外来語の表記 (1991) và ウィ, ウェ, ウォ.
CREATE TEMP TABLE kana_seed (
  script text, group_kind text, row_key text, column_key text, symbol text, romaji text, ordinal smallint
) ON COMMIT DROP;
INSERT INTO kana_seed
SELECT r.script, r.group_kind, r.row_key, (ARRAY['a','i','u','e','o'])[s.n] AS column_key, s.symbol, s.romaji,
  (r.position * 5 + s.n)::smallint AS ordinal
FROM (VALUES
  (1, 'hiragana', 'basic', 'a', 'あ い う え お', 'a i u e o'),
  (2, 'hiragana', 'basic', 'ka', 'か き く け こ', 'ka ki ku ke ko'),
  (3, 'hiragana', 'basic', 'sa', 'さ し す せ そ', 'sa shi su se so'),
  (4, 'hiragana', 'basic', 'ta', 'た ち つ て と', 'ta chi tsu te to'),
  (5, 'hiragana', 'basic', 'na', 'な に ぬ ね の', 'na ni nu ne no'),
  (6, 'hiragana', 'basic', 'ha', 'は ひ ふ へ ほ', 'ha hi fu he ho'),
  (7, 'hiragana', 'basic', 'ma', 'ま み む め も', 'ma mi mu me mo'),
  (8, 'hiragana', 'basic', 'ya', 'や _ ゆ _ よ', 'ya _ yu _ yo'),
  (9, 'hiragana', 'basic', 'ra', 'ら り る れ ろ', 'ra ri ru re ro'),
  (10, 'hiragana', 'basic', 'wa', 'わ _ _ _ を', 'wa _ _ _ wo'),
  (11, 'hiragana', 'basic', 'n', 'ん _ _ _ _', 'n _ _ _ _'),
  (12, 'hiragana', 'voiced', 'ga', 'が ぎ ぐ げ ご', 'ga gi gu ge go'),
  (13, 'hiragana', 'voiced', 'za', 'ざ じ ず ぜ ぞ', 'za ji zu ze zo'),
  (14, 'hiragana', 'voiced', 'da', 'だ ぢ づ で ど', 'da ji zu de do'),
  (15, 'hiragana', 'voiced', 'ba', 'ば び ぶ べ ぼ', 'ba bi bu be bo'),
  (16, 'hiragana', 'voiced', 'pa', 'ぱ ぴ ぷ ぺ ぽ', 'pa pi pu pe po'),
  (17, 'hiragana', 'combo', 'kya', 'きゃ _ きゅ _ きょ', 'kya _ kyu _ kyo'),
  (18, 'hiragana', 'combo', 'sha', 'しゃ _ しゅ _ しょ', 'sha _ shu _ sho'),
  (19, 'hiragana', 'combo', 'cha', 'ちゃ _ ちゅ _ ちょ', 'cha _ chu _ cho'),
  (20, 'hiragana', 'combo', 'nya', 'にゃ _ にゅ _ にょ', 'nya _ nyu _ nyo'),
  (21, 'hiragana', 'combo', 'hya', 'ひゃ _ ひゅ _ ひょ', 'hya _ hyu _ hyo'),
  (22, 'hiragana', 'combo', 'mya', 'みゃ _ みゅ _ みょ', 'mya _ myu _ myo'),
  (23, 'hiragana', 'combo', 'rya', 'りゃ _ りゅ _ りょ', 'rya _ ryu _ ryo'),
  (24, 'hiragana', 'combo', 'gya', 'ぎゃ _ ぎゅ _ ぎょ', 'gya _ gyu _ gyo'),
  (25, 'hiragana', 'combo', 'ja', 'じゃ _ じゅ _ じょ', 'ja _ ju _ jo'),
  (26, 'hiragana', 'combo', 'bya', 'びゃ _ びゅ _ びょ', 'bya _ byu _ byo'),
  (27, 'hiragana', 'combo', 'pya', 'ぴゃ _ ぴゅ _ ぴょ', 'pya _ pyu _ pyo'),
  (28, 'katakana', 'basic', 'a', 'ア イ ウ エ オ', 'a i u e o'),
  (29, 'katakana', 'basic', 'ka', 'カ キ ク ケ コ', 'ka ki ku ke ko'),
  (30, 'katakana', 'basic', 'sa', 'サ シ ス セ ソ', 'sa shi su se so'),
  (31, 'katakana', 'basic', 'ta', 'タ チ ツ テ ト', 'ta chi tsu te to'),
  (32, 'katakana', 'basic', 'na', 'ナ ニ ヌ ネ ノ', 'na ni nu ne no'),
  (33, 'katakana', 'basic', 'ha', 'ハ ヒ フ ヘ ホ', 'ha hi fu he ho'),
  (34, 'katakana', 'basic', 'ma', 'マ ミ ム メ モ', 'ma mi mu me mo'),
  (35, 'katakana', 'basic', 'ya', 'ヤ _ ユ _ ヨ', 'ya _ yu _ yo'),
  (36, 'katakana', 'basic', 'ra', 'ラ リ ル レ ロ', 'ra ri ru re ro'),
  (37, 'katakana', 'basic', 'wa', 'ワ _ _ _ ヲ', 'wa _ _ _ wo'),
  (38, 'katakana', 'basic', 'n', 'ン _ _ _ _', 'n _ _ _ _'),
  (39, 'katakana', 'voiced', 'ga', 'ガ ギ グ ゲ ゴ', 'ga gi gu ge go'),
  (40, 'katakana', 'voiced', 'za', 'ザ ジ ズ ゼ ゾ', 'za ji zu ze zo'),
  (41, 'katakana', 'voiced', 'da', 'ダ ヂ ヅ デ ド', 'da ji zu de do'),
  (42, 'katakana', 'voiced', 'ba', 'バ ビ ブ ベ ボ', 'ba bi bu be bo'),
  (43, 'katakana', 'voiced', 'pa', 'パ ピ プ ペ ポ', 'pa pi pu pe po'),
  (44, 'katakana', 'combo', 'kya', 'キャ _ キュ _ キョ', 'kya _ kyu _ kyo'),
  (45, 'katakana', 'combo', 'sha', 'シャ _ シュ _ ショ', 'sha _ shu _ sho'),
  (46, 'katakana', 'combo', 'cha', 'チャ _ チュ _ チョ', 'cha _ chu _ cho'),
  (47, 'katakana', 'combo', 'nya', 'ニャ _ ニュ _ ニョ', 'nya _ nyu _ nyo'),
  (48, 'katakana', 'combo', 'hya', 'ヒャ _ ヒュ _ ヒョ', 'hya _ hyu _ hyo'),
  (49, 'katakana', 'combo', 'mya', 'ミャ _ ミュ _ ミョ', 'mya _ myu _ myo'),
  (50, 'katakana', 'combo', 'rya', 'リャ _ リュ _ リョ', 'rya _ ryu _ ryo'),
  (51, 'katakana', 'combo', 'gya', 'ギャ _ ギュ _ ギョ', 'gya _ gyu _ gyo'),
  (52, 'katakana', 'combo', 'ja', 'ジャ _ ジュ _ ジョ', 'ja _ ju _ jo'),
  (53, 'katakana', 'combo', 'bya', 'ビャ _ ビュ _ ビョ', 'bya _ byu _ byo'),
  (54, 'katakana', 'combo', 'pya', 'ピャ _ ピュ _ ピョ', 'pya _ pyu _ pyo'),
  (55, 'katakana', 'loanword', 'wi', '_ ウィ _ ウェ ウォ', '_ wi _ we wo'),
  (56, 'katakana', 'loanword', 'she', '_ _ _ シェ _', '_ _ _ she _'),
  (57, 'katakana', 'loanword', 'je', '_ _ _ ジェ _', '_ _ _ je _'),
  (58, 'katakana', 'loanword', 'che', '_ _ _ チェ _', '_ _ _ che _'),
  (59, 'katakana', 'loanword', 'tsa', 'ツァ _ _ ツェ ツォ', 'tsa _ _ tse tso'),
  (60, 'katakana', 'loanword', 'ti', '_ ティ _ _ _', '_ ti _ _ _'),
  (61, 'katakana', 'loanword', 'di', '_ ディ デュ _ _', '_ di dyu _ _'),
  (62, 'katakana', 'loanword', 'fa', 'ファ フィ _ フェ フォ', 'fa fi _ fe fo')
) AS r (position, script, group_kind, row_key, symbols, romaji),
ROWS FROM (unnest(string_to_array(r.symbols, ' ')), unnest(string_to_array(r.romaji, ' '))) WITH ORDINALITY AS s (symbol, romaji, n)
WHERE s.symbol <> '_';

INSERT INTO content.item (language_code, kind, level_id, slug, label, status)
SELECT 'ja', 'ja_kana', l.id, concat_ws('-', s.script, s.group_kind, s.row_key, s.column_key), s.symbol, 'published'
FROM kana_seed s
JOIN content.level l ON l.language_code = 'ja' AND l.code = 'N5'
WHERE NOT EXISTS (SELECT 1 FROM lang_ja.kana k WHERE k.symbol = s.symbol)
ORDER BY s.ordinal;

INSERT INTO lang_ja.kana (item_id, script, symbol, romaji)
SELECT i.id, s.script, s.symbol, s.romaji
FROM kana_seed s JOIN content.item i ON i.language_code = 'ja' AND i.kind = 'ja_kana' AND i.label = s.symbol
ON CONFLICT (symbol) DO NOTHING;

UPDATE lang_ja.kana k
SET script = s.script, romaji = s.romaji, group_kind = s.group_kind, row_key = s.row_key, column_key = s.column_key, ordinal = s.ordinal
FROM kana_seed s WHERE s.symbol = k.symbol;
UPDATE content.item i SET status = 'published' FROM lang_ja.kana k WHERE k.item_id = i.id;

ALTER TABLE lang_ja.kana
  ALTER COLUMN group_kind SET NOT NULL,
  ALTER COLUMN row_key SET NOT NULL,
  ALTER COLUMN column_key SET NOT NULL,
  ALTER COLUMN ordinal SET NOT NULL;

-- Chữ viết có hai thẻ riêng, vì đọc được chưa chắc viết được. Từ và mẫu câu có một thẻ nhớ nghĩa.
ALTER TABLE learning.review_card
  ADD COLUMN facet text NOT NULL DEFAULT 'recall' CHECK (facet IN ('recall','read','write')),
  DROP CONSTRAINT review_card_user_id_item_id_key,
  ADD UNIQUE (user_id, item_id, facet);

-- Kết quả viết tay do thiết bị chấm. Không lưu nét của người học. id do thiết bị tạo, nên gửi lại không tính hai lần.
CREATE TABLE learning.handwriting_attempt (
  id                  uuid PRIMARY KEY,
  user_id             uuid NOT NULL,
  item_id             uuid NOT NULL,
  language_code       text NOT NULL,
  passed              boolean NOT NULL,
  used_hint           boolean NOT NULL,
  -- Số lần đã viết chữ này trong lượt, và loại lỗi ở lần đầu.
  tries               smallint NOT NULL CHECK (tries > 0),
  issues              text[] NOT NULL,
  evaluator_version   text NOT NULL,
  stroke_data_version text NOT NULL,
  written_at          timestamptz NOT NULL,
  FOREIGN KEY (user_id, language_code) REFERENCES learning.enrollment (user_id, language_code) ON DELETE CASCADE,
  FOREIGN KEY (item_id, language_code) REFERENCES content.item (id, language_code)
);
CREATE INDEX handwriting_attempt_item_idx ON learning.handwriting_attempt (user_id, item_id, written_at DESC);
