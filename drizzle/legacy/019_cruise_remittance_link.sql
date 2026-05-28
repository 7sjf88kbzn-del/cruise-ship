-- Remittance link status

ALTER TABLE cruise_remittance
  ADD COLUMN IF NOT EXISTS is_linked BOOLEAN NOT NULL DEFAULT FALSE,
  ADD COLUMN IF NOT EXISTS linked_at TIMESTAMPTZ;

CREATE INDEX IF NOT EXISTS idx_cruise_remittance_is_linked
  ON cruise_remittance(is_linked);
