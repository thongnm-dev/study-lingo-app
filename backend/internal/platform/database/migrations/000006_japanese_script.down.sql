DROP TABLE learning.handwriting_attempt;
DELETE FROM learning.review_card WHERE facet <> 'recall';
ALTER TABLE learning.review_card DROP CONSTRAINT review_card_user_id_item_id_facet_key, DROP COLUMN facet, ADD UNIQUE (user_id, item_id);
ALTER TABLE lang_ja.kana DROP COLUMN group_kind, DROP COLUMN row_key, DROP COLUMN column_key, DROP COLUMN ordinal;
