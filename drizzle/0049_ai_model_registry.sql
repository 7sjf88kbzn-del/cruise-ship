CREATE TABLE IF NOT EXISTS ai_model_registry (
  id BIGSERIAL PRIMARY KEY,
  model_id VARCHAR(120) NOT NULL UNIQUE,
  label VARCHAR(120) NOT NULL,
  provider VARCHAR(40) NOT NULL DEFAULT 'openai_compatible',
  base_url TEXT NOT NULL,
  provider_model VARCHAR(160) NOT NULL,
  api_key_ciphertext TEXT NULL,
  api_key_preview VARCHAR(32) NULL,
  enabled BOOLEAN NOT NULL DEFAULT TRUE,
  is_default BOOLEAN NOT NULL DEFAULT FALSE,
  allowed_portals TEXT[] NOT NULL DEFAULT ARRAY['admin', 'primary', 'secondary']::TEXT[],
  enable_stream BOOLEAN NULL,
  default_temperature NUMERIC(6, 4) NULL,
  max_output_tokens INTEGER NULL,
  timeout_ms INTEGER NULL,
  max_input_chars INTEGER NULL,
  max_tool_rounds INTEGER NULL,
  updated_by_user_id BIGINT NULL REFERENCES user_account(id) ON DELETE SET NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_ai_model_registry_model_id
  ON ai_model_registry (model_id);

CREATE INDEX IF NOT EXISTS idx_ai_model_registry_enabled
  ON ai_model_registry (enabled);

CREATE INDEX IF NOT EXISTS idx_ai_model_registry_is_default
  ON ai_model_registry (is_default);

CREATE INDEX IF NOT EXISTS idx_ai_model_registry_updated_by_user_id
  ON ai_model_registry (updated_by_user_id);
