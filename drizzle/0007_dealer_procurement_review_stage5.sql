CREATE TABLE IF NOT EXISTS dealer_procurement_confirmation_placeholder (
  id BIGSERIAL PRIMARY KEY,
  procurement_application_id BIGINT NOT NULL UNIQUE REFERENCES dealer_procurement_application(id) ON DELETE CASCADE,
  generated_by_user_id BIGINT NOT NULL REFERENCES user_account(id),
  generated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_dealer_procurement_confirmation_application
  ON dealer_procurement_confirmation_placeholder(procurement_application_id);
