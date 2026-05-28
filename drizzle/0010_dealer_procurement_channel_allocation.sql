CREATE TABLE IF NOT EXISTS dealer_procurement_application_channel_allocation (
  id BIGSERIAL PRIMARY KEY,
  procurement_application_id BIGINT NOT NULL REFERENCES dealer_procurement_application(id) ON DELETE CASCADE,
  channel_type VARCHAR(20) NOT NULL,
  quantity INTEGER NOT NULL,
  created_by_user_id BIGINT REFERENCES user_account(id) ON DELETE SET NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE (procurement_application_id, channel_type),
  CHECK (channel_type IN ('bl', 'buyout', 'fit')),
  CHECK (quantity > 0)
);

CREATE INDEX IF NOT EXISTS idx_dealer_procurement_channel_allocation_application
  ON dealer_procurement_application_channel_allocation(procurement_application_id);
