CREATE TABLE IF NOT EXISTS ai_user_access (
  id BIGSERIAL PRIMARY KEY,
  user_id BIGINT NOT NULL UNIQUE REFERENCES user_account(id) ON DELETE CASCADE,
  enabled BOOLEAN NOT NULL DEFAULT FALSE,
  updated_by_user_id BIGINT NULL REFERENCES user_account(id) ON DELETE SET NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_ai_user_access_user_id
  ON ai_user_access (user_id);

CREATE INDEX IF NOT EXISTS idx_ai_user_access_enabled
  ON ai_user_access (enabled);

CREATE INDEX IF NOT EXISTS idx_ai_user_access_updated_by_user_id
  ON ai_user_access (updated_by_user_id);
