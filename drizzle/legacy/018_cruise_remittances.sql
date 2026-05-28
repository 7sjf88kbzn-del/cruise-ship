-- Cruise remittance records

CREATE TABLE IF NOT EXISTS cruise_remittance (
  id BIGSERIAL PRIMARY KEY,
  itinerary_id BIGINT NOT NULL REFERENCES cruise_itinerary(id) ON DELETE CASCADE,
  supplier_id BIGINT REFERENCES supplier(id) ON DELETE SET NULL,
  transaction_time TIMESTAMPTZ NOT NULL,
  credit_amount NUMERIC(14, 2) NOT NULL DEFAULT 0,
  debit_amount NUMERIC(14, 2) NOT NULL DEFAULT 0,
  summary VARCHAR(200),
  counterparty_name VARCHAR(160) NOT NULL,
  counterparty_account VARCHAR(120) NOT NULL,
  remark TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_cruise_remittance_itinerary_id
  ON cruise_remittance(itinerary_id);
