CREATE TABLE IF NOT EXISTS ai_model_switch (
  id BIGSERIAL PRIMARY KEY,
  model_id VARCHAR(120) NOT NULL UNIQUE,
  enabled BOOLEAN NOT NULL DEFAULT TRUE,
  updated_by_user_id BIGINT NULL REFERENCES user_account(id) ON DELETE SET NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_ai_model_switch_model_id
  ON ai_model_switch (model_id);

CREATE INDEX IF NOT EXISTS idx_ai_model_switch_updated_by_user_id
  ON ai_model_switch (updated_by_user_id);
