ALTER TABLE booking_application
  ADD COLUMN IF NOT EXISTS booking_source VARCHAR(20) NOT NULL DEFAULT 'platform';

ALTER TABLE booking_application
  ADD COLUMN IF NOT EXISTS source_primary_dealer_id BIGINT REFERENCES dealer_organization(id) ON DELETE SET NULL;

ALTER TABLE booking_application
  ADD COLUMN IF NOT EXISTS secondary_dealer_id BIGINT REFERENCES dealer_organization(id) ON DELETE SET NULL;

ALTER TABLE booking_application
  ADD COLUMN IF NOT EXISTS created_by_user_id BIGINT REFERENCES user_account(id) ON DELETE SET NULL;

ALTER TABLE booking_application
  DROP CONSTRAINT IF EXISTS booking_application_booking_source_check;

ALTER TABLE booking_application
  ADD CONSTRAINT booking_application_booking_source_check
  CHECK (booking_source IN ('platform', 'primary', 'secondary'));

CREATE INDEX IF NOT EXISTS idx_booking_application_booking_source
  ON booking_application(booking_source);

CREATE INDEX IF NOT EXISTS idx_booking_application_source_primary_dealer
  ON booking_application(source_primary_dealer_id, itinerary_id);

CREATE INDEX IF NOT EXISTS idx_booking_application_secondary_dealer
  ON booking_application(secondary_dealer_id, itinerary_id);

CREATE TABLE IF NOT EXISTS dealer_inventory_booking_allocation (
  id BIGSERIAL PRIMARY KEY,
  booking_application_id BIGINT NOT NULL REFERENCES booking_application(id) ON DELETE CASCADE,
  booking_cabin_id BIGINT REFERENCES booking_cabin(id) ON DELETE CASCADE,
  dealer_inventory_lot_id BIGINT NOT NULL REFERENCES dealer_inventory_lot(id) ON DELETE CASCADE,
  quantity INTEGER NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CHECK (quantity > 0)
);

CREATE INDEX IF NOT EXISTS idx_dealer_inventory_booking_allocation_booking
  ON dealer_inventory_booking_allocation(booking_application_id);

CREATE INDEX IF NOT EXISTS idx_dealer_inventory_booking_allocation_lot
  ON dealer_inventory_booking_allocation(dealer_inventory_lot_id);

CREATE INDEX IF NOT EXISTS idx_dealer_inventory_booking_allocation_booking_cabin
  ON dealer_inventory_booking_allocation(booking_cabin_id);
