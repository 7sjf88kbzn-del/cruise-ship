-- Add cabin records and costs by supplier

CREATE TABLE IF NOT EXISTS add_cabin_batch (
  id BIGSERIAL PRIMARY KEY,
  itinerary_id BIGINT NOT NULL REFERENCES cruise_itinerary(id) ON DELETE CASCADE,
  supplier_id BIGINT REFERENCES supplier(id) ON DELETE SET NULL,
  supplier_name VARCHAR(160),
  operator_name VARCHAR(120),
  total_qty INTEGER NOT NULL DEFAULT 0,
  total_cost NUMERIC(14, 2) NOT NULL DEFAULT 0,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS add_cabin_item (
  id BIGSERIAL PRIMARY KEY,
  batch_id BIGINT NOT NULL REFERENCES add_cabin_batch(id) ON DELETE CASCADE,
  cabin_id BIGINT NOT NULL REFERENCES cruise_cabin(id) ON DELETE CASCADE,
  quantity INTEGER NOT NULL DEFAULT 0,
  unit_price NUMERIC(14, 2) NOT NULL DEFAULT 0
);

CREATE INDEX IF NOT EXISTS idx_add_cabin_batch_itinerary_id ON add_cabin_batch(itinerary_id);
CREATE INDEX IF NOT EXISTS idx_add_cabin_item_batch_id ON add_cabin_item(batch_id);
