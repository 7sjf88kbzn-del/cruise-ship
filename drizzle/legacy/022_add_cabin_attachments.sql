-- Add attachments for add cabin batches

ALTER TABLE IF EXISTS add_cabin_batch
  ADD COLUMN IF NOT EXISTS attachments TEXT[];
