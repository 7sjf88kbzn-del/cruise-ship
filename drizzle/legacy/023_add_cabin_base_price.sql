-- Add optional base price for cruise cabin master data

ALTER TABLE IF EXISTS cruise_cabin
  ADD COLUMN IF NOT EXISTS base_price NUMERIC(12, 2);
