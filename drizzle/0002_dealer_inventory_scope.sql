CREATE TABLE IF NOT EXISTS dealer_itinerary_inventory (
  id BIGSERIAL PRIMARY KEY,
  dealer_organization_id BIGINT NOT NULL REFERENCES dealer_organization(id) ON DELETE CASCADE,
  itinerary_id BIGINT NOT NULL REFERENCES cruise_itinerary(id) ON DELETE CASCADE,
  cabin_id BIGINT NOT NULL REFERENCES cruise_cabin(id) ON DELETE CASCADE,
  channel_type VARCHAR(20) NOT NULL,
  quantity INTEGER NOT NULL DEFAULT 0,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE (dealer_organization_id, itinerary_id, cabin_id, channel_type),
  CHECK (channel_type IN ('bl', 'buyout', 'fit')),
  CHECK (quantity >= 0)
);

CREATE INDEX IF NOT EXISTS idx_dealer_itinerary_inventory_org
  ON dealer_itinerary_inventory(dealer_organization_id);

CREATE INDEX IF NOT EXISTS idx_dealer_itinerary_inventory_itinerary
  ON dealer_itinerary_inventory(itinerary_id);

CREATE INDEX IF NOT EXISTS idx_dealer_itinerary_inventory_org_itinerary
  ON dealer_itinerary_inventory(dealer_organization_id, itinerary_id);

INSERT INTO dealer_itinerary_inventory (
  dealer_organization_id,
  itinerary_id,
  cabin_id,
  channel_type,
  quantity
)
SELECT
  d.id,
  a.itinerary_id,
  a.cabin_id,
  a.channel_type,
  a.quantity
FROM dealer_organization d
CROSS JOIN itinerary_cabin_allocation a
ON CONFLICT (dealer_organization_id, itinerary_id, cabin_id, channel_type) DO NOTHING;
