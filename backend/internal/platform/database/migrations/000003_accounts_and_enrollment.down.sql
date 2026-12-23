DROP TABLE learning.enrollment;
DROP TABLE content.level;
DROP TABLE content.framework;
DROP TABLE content.language;
ALTER TABLE identity.session DROP COLUMN created_at, DROP COLUMN last_seen_at;
