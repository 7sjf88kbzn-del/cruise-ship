-- Add mutable cost fields and revision audit for add-cabin batches

ALTER TABLE IF EXISTS add_cabin_batch
  ADD COLUMN IF NOT EXISTS cost_status VARCHAR(16) NOT NULL DEFAULT 'pending',
  ADD COLUMN IF NOT EXISTS cost_note TEXT,
  ADD COLUMN IF NOT EXISTS updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  ADD COLUMN IF NOT EXISTS cost_finalized_at TIMESTAMPTZ;

ALTER TABLE IF EXISTS add_cabin_batch
  DROP CONSTRAINT IF EXISTS add_cabin_batch_cost_status_check;

ALTER TABLE IF EXISTS add_cabin_batch
  ADD CONSTRAINT add_cabin_batch_cost_status_check
  CHECK (cost_status IN ('pending', 'estimated', 'final'));

UPDATE add_cabin_batch
SET
  cost_status = CASE WHEN total_cost > 0 THEN 'final' ELSE 'pending' END,
  updated_at = COALESCE(updated_at, created_at, NOW()),
  cost_finalized_at = CASE
    WHEN total_cost > 0 THEN COALESCE(cost_finalized_at, created_at, NOW())
    ELSE NULL
  END
WHERE cost_status IS NULL
   OR cost_status = '';

CREATE TABLE IF NOT EXISTS add_cabin_cost_revision (
  id BIGSERIAL PRIMARY KEY,
  batch_id BIGINT NOT NULL REFERENCES add_cabin_batch(id) ON DELETE CASCADE,
  before_total_cost NUMERIC(14, 2) NOT NULL DEFAULT 0,
  after_total_cost NUMERIC(14, 2) NOT NULL DEFAULT 0,
  before_status VARCHAR(16) NOT NULL,
  after_status VARCHAR(16) NOT NULL,
  reason TEXT,
  revised_by VARCHAR(120),
  item_snapshot JSONB NOT NULL DEFAULT '[]'::jsonb,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_add_cabin_cost_revision_batch_id
  ON add_cabin_cost_revision(batch_id, created_at DESC);
