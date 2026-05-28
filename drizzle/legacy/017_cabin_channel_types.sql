-- Add cabin channel type support (BL / BUYOUT / FIT)

ALTER TABLE itinerary_cabin_allocation
  ADD COLUMN IF NOT EXISTS channel_type VARCHAR(12) NOT NULL DEFAULT 'fit';

UPDATE itinerary_cabin_allocation
  SET channel_type = 'fit'
  WHERE channel_type IS NULL;

ALTER TABLE itinerary_cabin_allocation
  DROP CONSTRAINT IF EXISTS itinerary_cabin_allocation_channel_check;

ALTER TABLE itinerary_cabin_allocation
  ADD CONSTRAINT itinerary_cabin_allocation_channel_check
  CHECK (channel_type IN ('bl', 'buyout', 'fit'));

ALTER TABLE itinerary_cabin_allocation
  DROP CONSTRAINT IF EXISTS itinerary_cabin_allocation_itinerary_id_cabin_id_key;

ALTER TABLE itinerary_cabin_allocation
  ADD CONSTRAINT itinerary_cabin_allocation_itinerary_id_cabin_id_channel_key
  UNIQUE (itinerary_id, cabin_id, channel_type);

CREATE INDEX IF NOT EXISTS idx_itinerary_cabin_allocation_channel
  ON itinerary_cabin_allocation(itinerary_id, channel_type);

ALTER TABLE add_cabin_item
  ADD COLUMN IF NOT EXISTS channel_type VARCHAR(12) NOT NULL DEFAULT 'fit';

UPDATE add_cabin_item
  SET channel_type = 'fit'
  WHERE channel_type IS NULL;

ALTER TABLE add_cabin_item
  DROP CONSTRAINT IF EXISTS add_cabin_item_channel_check;

ALTER TABLE add_cabin_item
  ADD CONSTRAINT add_cabin_item_channel_check
  CHECK (channel_type IN ('bl', 'buyout', 'fit'));

CREATE INDEX IF NOT EXISTS idx_add_cabin_item_channel
  ON add_cabin_item(channel_type);

ALTER TABLE booking_cabin
  ADD COLUMN IF NOT EXISTS channel_type VARCHAR(12) NOT NULL DEFAULT 'fit';

UPDATE booking_cabin
  SET channel_type = 'fit'
  WHERE channel_type IS NULL;

ALTER TABLE booking_cabin
  DROP CONSTRAINT IF EXISTS booking_cabin_channel_check;

ALTER TABLE booking_cabin
  ADD CONSTRAINT booking_cabin_channel_check
  CHECK (channel_type IN ('bl', 'buyout', 'fit'));

CREATE INDEX IF NOT EXISTS idx_booking_cabin_channel
  ON booking_cabin(channel_type);
