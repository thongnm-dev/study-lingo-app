-- name: ListLevels :many
SELECT la.code AS language_code, la.name_vi, le.id, le.code, le.is_open FROM content.language la
JOIN content.framework f ON f.language_code = la.code AND f.is_current
JOIN content.level le ON le.framework_id = f.id
WHERE la.is_active
ORDER BY la.code, le.ordinal;
