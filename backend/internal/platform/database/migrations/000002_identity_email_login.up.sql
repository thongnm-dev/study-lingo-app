CREATE TABLE identity.user_account (
  id                uuid PRIMARY KEY DEFAULT uuidv7(),
  email             text NOT NULL,
  email_verified_at timestamptz,
  display_name      text NOT NULL,
  timezone          text NOT NULL DEFAULT 'Asia/Ho_Chi_Minh',
  role              text NOT NULL DEFAULT 'learner' CHECK (role IN ('learner','author','reviewer','admin')),
  status            text NOT NULL DEFAULT 'active' CHECK (status IN ('active','locked','deleting')),
  settings          jsonb NOT NULL DEFAULT '{}',
  created_at        timestamptz NOT NULL DEFAULT now()
);
CREATE UNIQUE INDEX user_account_email_key ON identity.user_account (lower(email));

CREATE TABLE identity.auth_identity (
  id          uuid PRIMARY KEY DEFAULT uuidv7(),
  user_id     uuid NOT NULL REFERENCES identity.user_account ON DELETE CASCADE,
  provider    text NOT NULL CHECK (provider IN ('password','google','apple')),
  subject     text NOT NULL,
  secret_hash text,
  UNIQUE (provider, subject),
  UNIQUE (user_id, provider),
  CHECK ((provider = 'password') = (secret_hash IS NOT NULL))
);

CREATE TABLE identity.session (
  id         uuid PRIMARY KEY DEFAULT uuidv7(),
  user_id    uuid NOT NULL REFERENCES identity.user_account ON DELETE CASCADE,
  token_hash text NOT NULL UNIQUE,
  platform   text NOT NULL CHECK (platform IN ('web','ios','android')),
  expires_at timestamptz NOT NULL,
  revoked_at timestamptz
);
CREATE INDEX session_user_idx ON identity.session (user_id) WHERE revoked_at IS NULL;

CREATE TABLE identity.consent (
  id           uuid PRIMARY KEY DEFAULT uuidv7(),
  user_id      uuid NOT NULL REFERENCES identity.user_account ON DELETE CASCADE,
  purpose      text NOT NULL CHECK (purpose IN ('terms','privacy','age_16','analytics','voice_processing')),
  version      text NOT NULL,
  granted_at   timestamptz NOT NULL DEFAULT now(),
  withdrawn_at timestamptz
);
CREATE UNIQUE INDEX consent_active_key ON identity.consent (user_id, purpose) WHERE withdrawn_at IS NULL;

-- Một lần gửi mã qua email. Đăng ký chưa xác minh chỉ nằm ở đây, chưa tạo tài khoản.
CREATE TABLE identity.email_challenge (
  token_hash    text PRIMARY KEY,
  purpose       text NOT NULL CHECK (purpose IN ('register','reset_code','reset_ready')),
  email         text NOT NULL,
  code_hash     text NOT NULL,
  password_hash text,
  attempts      smallint NOT NULL DEFAULT 0,
  expires_at    timestamptz NOT NULL,
  CHECK ((purpose = 'register') = (password_hash IS NOT NULL))
);
CREATE INDEX email_challenge_expires_idx ON identity.email_challenge (expires_at);

-- key là bản băm của email hoặc địa chỉ mạng, không lưu giá trị gốc.
CREATE TABLE identity.rate_limit (
  key       text PRIMARY KEY,
  hits      integer NOT NULL,
  resets_at timestamptz NOT NULL
);
CREATE INDEX rate_limit_resets_idx ON identity.rate_limit (resets_at);
