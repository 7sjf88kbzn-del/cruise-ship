-- Cost supplement items for booking applications

CREATE TABLE IF NOT EXISTS booking_cost_item (
  id BIGSERIAL PRIMARY KEY,
  booking_application_id BIGINT NOT NULL REFERENCES booking_application(id) ON DELETE CASCADE,
  cost_name VARCHAR(120) NOT NULL,
  amount NUMERIC(14, 2) NOT NULL DEFAULT 0,
  attachments TEXT[],
  remark TEXT,
  sort_order INTEGER NOT NULL DEFAULT 0,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_booking_cost_item_booking_id
  ON booking_cost_item(booking_application_id);
