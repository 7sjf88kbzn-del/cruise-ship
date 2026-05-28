CREATE TABLE IF NOT EXISTS primary_real_inventory (
  id BIGSERIAL PRIMARY KEY,
  primary_dealer_id BIGINT NOT NULL REFERENCES dealer_organization(id) ON DELETE CASCADE,
  itinerary_id BIGINT NOT NULL REFERENCES cruise_itinerary(id) ON DELETE CASCADE,
  cabin_id BIGINT NOT NULL REFERENCES cruise_cabin(id) ON DELETE CASCADE,
  quantity INTEGER NOT NULL DEFAULT 0,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE (primary_dealer_id, itinerary_id, cabin_id),
  CHECK (quantity >= 0)
);

CREATE INDEX IF NOT EXISTS idx_primary_real_inventory_primary_itinerary
  ON primary_real_inventory(primary_dealer_id, itinerary_id);

CREATE INDEX IF NOT EXISTS idx_primary_real_inventory_itinerary
  ON primary_real_inventory(itinerary_id);

CREATE TABLE IF NOT EXISTS primary_real_inventory_adjustment (
  id BIGSERIAL PRIMARY KEY,
  primary_dealer_id BIGINT NOT NULL REFERENCES dealer_organization(id) ON DELETE CASCADE,
  itinerary_id BIGINT NOT NULL REFERENCES cruise_itinerary(id) ON DELETE CASCADE,
  cabin_id BIGINT NOT NULL REFERENCES cruise_cabin(id) ON DELETE CASCADE,
  operator_user_id BIGINT REFERENCES user_account(id) ON DELETE SET NULL,
  before_quantity INTEGER NOT NULL DEFAULT 0,
  after_quantity INTEGER NOT NULL DEFAULT 0,
  reason TEXT NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CHECK (before_quantity >= 0),
  CHECK (after_quantity >= 0)
);

CREATE INDEX IF NOT EXISTS idx_primary_real_inventory_adjustment_primary_itinerary
  ON primary_real_inventory_adjustment(primary_dealer_id, itinerary_id, created_at DESC);

CREATE INDEX IF NOT EXISTS idx_primary_real_inventory_adjustment_cabin
  ON primary_real_inventory_adjustment(cabin_id, created_at DESC);

INSERT INTO primary_real_inventory (
  primary_dealer_id,
  itinerary_id,
  cabin_id,
  quantity
)
SELECT
  di.dealer_organization_id,
  di.itinerary_id,
  di.cabin_id,
  GREATEST(COALESCE(di.quantity, 0), 0)
FROM dealer_itinerary_inventory di
INNER JOIN dealer_organization d
  ON d.id = di.dealer_organization_id
 AND d.dealer_type = 'primary'
ON CONFLICT (primary_dealer_id, itinerary_id, cabin_id)
DO UPDATE SET
  quantity = EXCLUDED.quantity,
  updated_at = NOW();
