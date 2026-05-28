ALTER TABLE cruise_cabin
  ADD COLUMN IF NOT EXISTS capacity INTEGER;

UPDATE cruise_cabin
SET capacity = COALESCE(capacity, capacity_max, capacity_min, 1)
WHERE capacity IS NULL;

ALTER TABLE cruise_cabin
  ALTER COLUMN capacity SET NOT NULL;

ALTER TABLE cruise_cabin
  DROP CONSTRAINT IF EXISTS cruise_cabin_capacity_check;

ALTER TABLE cruise_cabin
  ADD CONSTRAINT cruise_cabin_capacity_check CHECK (capacity > 0);

ALTER TABLE cruise_cabin
  DROP COLUMN IF EXISTS capacity_max,
  DROP COLUMN IF EXISTS capacity_min;

ALTER TABLE booking_extra_fee
  ADD COLUMN IF NOT EXISTS quantity INTEGER;

UPDATE booking_extra_fee
SET quantity = COALESCE(quantity, 1)
WHERE quantity IS NULL;

ALTER TABLE booking_extra_fee
  ALTER COLUMN quantity SET NOT NULL,
  ALTER COLUMN quantity SET DEFAULT 1;

ALTER TABLE booking_extra_fee
  DROP CONSTRAINT IF EXISTS booking_extra_fee_quantity_check;

ALTER TABLE booking_extra_fee
  ADD CONSTRAINT booking_extra_fee_quantity_check CHECK (quantity > 0);
