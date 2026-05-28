CREATE TABLE IF NOT EXISTS dealer_quota_request_price_adjustment_batch (
  id BIGSERIAL PRIMARY KEY,
  quota_request_id BIGINT NOT NULL REFERENCES dealer_quota_request(id) ON DELETE CASCADE,
  adjusted_by_user_id BIGINT REFERENCES user_account(id) ON DELETE SET NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_dqr_price_adjustment_batch_request
  ON dealer_quota_request_price_adjustment_batch(quota_request_id, created_at DESC);

CREATE INDEX IF NOT EXISTS idx_dqr_price_adjustment_batch_operator
  ON dealer_quota_request_price_adjustment_batch(adjusted_by_user_id, created_at DESC);

CREATE TABLE IF NOT EXISTS dealer_quota_request_price_adjustment_item (
  id BIGSERIAL PRIMARY KEY,
  batch_id BIGINT NOT NULL REFERENCES dealer_quota_request_price_adjustment_batch(id) ON DELETE CASCADE,
  quota_request_id BIGINT NOT NULL REFERENCES dealer_quota_request(id) ON DELETE CASCADE,
  quota_request_item_id BIGINT NOT NULL REFERENCES dealer_procurement_application(id) ON DELETE CASCADE,
  cabin_id BIGINT NOT NULL REFERENCES cruise_cabin(id) ON DELETE RESTRICT,
  cabin_name_snapshot VARCHAR(120) NOT NULL,
  cabin_short_code_snapshot VARCHAR(40),
  before_requested_price NUMERIC(14, 2) NOT NULL,
  after_requested_price NUMERIC(14, 2) NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE (batch_id, quota_request_item_id),
  CHECK (before_requested_price >= 0),
  CHECK (after_requested_price >= 0),
  CHECK (before_requested_price <> after_requested_price)
);

CREATE INDEX IF NOT EXISTS idx_dqr_price_adjustment_item_batch
  ON dealer_quota_request_price_adjustment_item(batch_id, created_at DESC, id DESC);

CREATE INDEX IF NOT EXISTS idx_dqr_price_adjustment_item_request_item
  ON dealer_quota_request_price_adjustment_item(quota_request_id, quota_request_item_id, created_at DESC);
