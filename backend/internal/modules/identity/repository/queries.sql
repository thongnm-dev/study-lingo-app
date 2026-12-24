-- name: HitRateLimit :one
INSERT INTO identity.rate_limit AS r (key, hits, resets_at)
VALUES (@key, 1, now() + make_interval(secs => @window_seconds::float8))
ON CONFLICT (key) DO UPDATE SET
  hits = CASE WHEN r.resets_at <= now() THEN 1 ELSE r.hits + 1 END,
  resets_at = CASE WHEN r.resets_at <= now() THEN excluded.resets_at ELSE r.resets_at END
RETURNING hits, resets_at;

-- name: DeleteExpiredRateLimits :exec
DELETE FROM identity.rate_limit WHERE resets_at <= now();

-- name: DeleteExpiredChallenges :exec
DELETE FROM identity.email_challenge WHERE expires_at <= now();

-- name: CreateChallenge :exec
INSERT INTO identity.email_challenge (token_hash, purpose, email, code_hash, password_hash, expires_at)
VALUES (@token_hash, @purpose, @email, @code_hash, @password_hash, @expires_at);

-- name: TryChallenge :one
-- Tăng số lần thử trước khi so mã, nên nhiều yêu cầu cùng lúc vẫn không vượt giới hạn.
UPDATE identity.email_challenge SET attempts = attempts + 1
WHERE token_hash = @token_hash AND purpose = @purpose AND expires_at > now() AND attempts < @max_attempts
RETURNING code_hash;

-- name: ConsumeChallenge :one
DELETE FROM identity.email_challenge
WHERE token_hash = @token_hash AND purpose = @purpose AND expires_at > now()
RETURNING email, password_hash;

-- name: PasswordLogin :one
SELECT u.id, u.email, u.display_name, u.timezone, u.settings, i.secret_hash FROM identity.user_account u
JOIN identity.auth_identity i ON i.user_id = u.id AND i.provider = 'password'
WHERE lower(u.email) = @email AND u.status = 'active';

-- name: EmailExists :one
SELECT EXISTS (SELECT 1 FROM identity.user_account WHERE lower(email) = @email);

-- name: CreateUser :one
INSERT INTO identity.user_account (email, email_verified_at, display_name)
VALUES (@email, now(), @display_name)
RETURNING id;

-- name: CreatePasswordIdentity :exec
INSERT INTO identity.auth_identity (user_id, provider, subject, secret_hash)
VALUES (@user_id, 'password', @email, @secret_hash);

-- name: CreateConsents :exec
INSERT INTO identity.consent (user_id, purpose, version)
SELECT @user_id, unnest(@purposes::text[]), @version;

-- name: UpdatePassword :one
UPDATE identity.auth_identity i SET secret_hash = @secret_hash
FROM identity.user_account u
WHERE u.id = i.user_id AND i.provider = 'password' AND lower(u.email) = @email
RETURNING i.user_id;

-- name: CreateSession :exec
INSERT INTO identity.session (user_id, token_hash, platform, expires_at)
VALUES (@user_id, @token_hash, @platform, @expires_at);

-- name: SessionUser :one
SELECT s.id AS session_id, s.expires_at, u.id, u.email, u.display_name, u.timezone, u.settings FROM identity.session s
JOIN identity.user_account u ON u.id = s.user_id
WHERE s.token_hash = @token_hash AND s.revoked_at IS NULL AND s.expires_at > now() AND u.status = 'active';

-- name: RevokeSession :exec
UPDATE identity.session SET revoked_at = now() WHERE token_hash = @token_hash AND revoked_at IS NULL;

-- name: RevokeUserSessions :exec
UPDATE identity.session SET revoked_at = now() WHERE user_id = @user_id AND revoked_at IS NULL;

-- name: RenewSession :exec
UPDATE identity.session SET expires_at = @expires_at, last_seen_at = now() WHERE id = @id AND revoked_at IS NULL;

-- name: ListSessions :many
SELECT id, platform, created_at, last_seen_at FROM identity.session
WHERE user_id = @user_id AND revoked_at IS NULL AND expires_at > now()
ORDER BY last_seen_at DESC, id;

-- name: RevokeUserSession :execrows
UPDATE identity.session SET revoked_at = now() WHERE id = @id AND user_id = @user_id AND revoked_at IS NULL;

-- name: RevokeOtherSessions :exec
UPDATE identity.session SET revoked_at = now() WHERE user_id = @user_id AND id <> @keep_id AND revoked_at IS NULL;

-- name: UpdateProfile :one
UPDATE identity.user_account SET
  display_name = coalesce(sqlc.narg(display_name), display_name),
  timezone = coalesce(sqlc.narg(timezone), timezone),
  settings = settings || @settings
WHERE id = @id
RETURNING display_name, timezone, settings;

-- name: PasswordHash :one
SELECT secret_hash FROM identity.auth_identity WHERE user_id = @user_id AND provider = 'password';

-- name: SetPassword :exec
UPDATE identity.auth_identity SET secret_hash = @secret_hash WHERE user_id = @user_id AND provider = 'password';
