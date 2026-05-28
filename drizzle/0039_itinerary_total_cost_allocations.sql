CREATE TABLE IF NOT EXISTS itinerary_total_cost_allocation (
  id BIGSERIAL PRIMARY KEY,
  itinerary_id BIGINT NOT NULL REFERENCES cruise_itinerary(id) ON DELETE CASCADE,
  supplier_id BIGINT NOT NULL REFERENCES supplier(id) ON DELETE RESTRICT,
  supplier_name_snapshot VARCHAR(160) NOT NULL,
  amount NUMERIC(14, 2) NOT NULL DEFAULT 0,
  remark TEXT,
  sort_order INTEGER NOT NULL DEFAULT 0,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CONSTRAINT uq_itinerary_total_cost_allocation_supplier UNIQUE (itinerary_id, supplier_id),
  CONSTRAINT itinerary_total_cost_allocation_amount_check CHECK (amount >= 0)
);

CREATE INDEX IF NOT EXISTS idx_itinerary_total_cost_allocation_itinerary
  ON itinerary_total_cost_allocation(itinerary_id, sort_order ASC, id ASC);

ALTER TABLE itinerary_cabin_cost_revision
  ADD COLUMN IF NOT EXISTS before_allocations JSONB NOT NULL DEFAULT '[]'::jsonb;

ALTER TABLE itinerary_cabin_cost_revision
  ADD COLUMN IF NOT EXISTS after_allocations JSONB NOT NULL DEFAULT '[]'::jsonb;
