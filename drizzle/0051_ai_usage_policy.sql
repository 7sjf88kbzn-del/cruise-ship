CREATE TABLE IF NOT EXISTS ai_user_usage_policy (
  user_id BIGINT PRIMARY KEY REFERENCES user_account(id) ON DELETE CASCADE,
  daily_request_limit INTEGER,
  monthly_request_limit INTEGER,
  daily_token_limit INTEGER,
  monthly_token_limit INTEGER,
  updated_by_user_id BIGINT REFERENCES user_account(id) ON DELETE SET NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CONSTRAINT ai_user_usage_policy_daily_request_limit_check CHECK (
    daily_request_limit IS NULL OR daily_request_limit >= 0
  ),
  CONSTRAINT ai_user_usage_policy_monthly_request_limit_check CHECK (
    monthly_request_limit IS NULL OR monthly_request_limit >= 0
  ),
  CONSTRAINT ai_user_usage_policy_daily_token_limit_check CHECK (
    daily_token_limit IS NULL OR daily_token_limit >= 0
  ),
  CONSTRAINT ai_user_usage_policy_monthly_token_limit_check CHECK (
    monthly_token_limit IS NULL OR monthly_token_limit >= 0
  )
);

CREATE INDEX IF NOT EXISTS idx_ai_user_usage_policy_updated_by_user_id
  ON ai_user_usage_policy (updated_by_user_id);

CREATE INDEX IF NOT EXISTS idx_ai_user_usage_policy_updated_at
  ON ai_user_usage_policy (updated_at DESC);
