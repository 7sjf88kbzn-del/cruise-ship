CREATE TABLE IF NOT EXISTS ai_tool_switch (
  id BIGSERIAL PRIMARY KEY,
  tool_id VARCHAR(120) NOT NULL UNIQUE,
  enabled BOOLEAN NOT NULL DEFAULT TRUE,
  updated_by_user_id BIGINT REFERENCES user_account(id) ON DELETE SET NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_ai_tool_switch_tool_id
  ON ai_tool_switch (tool_id);

CREATE INDEX IF NOT EXISTS idx_ai_tool_switch_updated_by_user_id
  ON ai_tool_switch (updated_by_user_id);

CREATE TABLE IF NOT EXISTS ai_request_log (
  id BIGSERIAL PRIMARY KEY,
  conversation_id VARCHAR(80) NOT NULL,
  user_id BIGINT REFERENCES user_account(id) ON DELETE SET NULL,
  portal VARCHAR(20) NOT NULL,
  pathname VARCHAR(240),
  model_id VARCHAR(120),
  request_status VARCHAR(20) NOT NULL DEFAULT 'pending',
  error_code VARCHAR(80),
  input_chars INTEGER NOT NULL DEFAULT 0,
  prompt_tokens INTEGER NOT NULL DEFAULT 0,
  completion_tokens INTEGER NOT NULL DEFAULT 0,
  total_tokens INTEGER NOT NULL DEFAULT 0,
  latency_ms INTEGER,
  latest_user_message_excerpt TEXT,
  tool_call_count INTEGER NOT NULL DEFAULT 0,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CONSTRAINT ai_request_log_status_check CHECK (
    request_status IN ('pending', 'success', 'error')
  )
);

CREATE INDEX IF NOT EXISTS idx_ai_request_log_user_id
  ON ai_request_log (user_id);

CREATE INDEX IF NOT EXISTS idx_ai_request_log_created_at
  ON ai_request_log (created_at DESC);

CREATE INDEX IF NOT EXISTS idx_ai_request_log_request_status
  ON ai_request_log (request_status);

CREATE INDEX IF NOT EXISTS idx_ai_request_log_model_id
  ON ai_request_log (model_id);

CREATE TABLE IF NOT EXISTS ai_tool_call_log (
  id BIGSERIAL PRIMARY KEY,
  request_log_id BIGINT NOT NULL REFERENCES ai_request_log(id) ON DELETE CASCADE,
  tool_id VARCHAR(120) NOT NULL,
  tool_label VARCHAR(160),
  status VARCHAR(20) NOT NULL,
  error_code VARCHAR(80),
  duration_ms INTEGER,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CONSTRAINT ai_tool_call_log_status_check CHECK (
    status IN ('success', 'error', 'skipped')
  )
);

CREATE INDEX IF NOT EXISTS idx_ai_tool_call_log_request_log_id
  ON ai_tool_call_log (request_log_id);

CREATE INDEX IF NOT EXISTS idx_ai_tool_call_log_tool_id
  ON ai_tool_call_log (tool_id);

CREATE INDEX IF NOT EXISTS idx_ai_tool_call_log_status
  ON ai_tool_call_log (status);
