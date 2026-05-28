-- Companies and user profile fields

CREATE TABLE IF NOT EXISTS company (
  id BIGSERIAL PRIMARY KEY,
  name VARCHAR(120) NOT NULL UNIQUE,
  status VARCHAR(20) NOT NULL DEFAULT 'active',
  access_scope VARCHAR(20) NOT NULL DEFAULT 'own',
  permission_codes TEXT[] NOT NULL DEFAULT '{}',
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CHECK (status IN ('active', 'disabled')),
  CHECK (access_scope IN ('all', 'own'))
);

ALTER TABLE user_account
  ADD COLUMN IF NOT EXISTS company_id BIGINT REFERENCES company(id) ON DELETE SET NULL;

ALTER TABLE user_account
  ADD COLUMN IF NOT EXISTS phone VARCHAR(40);

ALTER TABLE user_account
  ADD COLUMN IF NOT EXISTS email VARCHAR(120);

ALTER TABLE user_account
  ADD COLUMN IF NOT EXISTS bio TEXT;

ALTER TABLE user_account
  ADD COLUMN IF NOT EXISTS avatar_url TEXT;

CREATE INDEX IF NOT EXISTS idx_user_account_company_id ON user_account(company_id);
