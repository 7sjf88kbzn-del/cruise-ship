CREATE TABLE IF NOT EXISTS secondary_offer_plan (
  id BIGSERIAL PRIMARY KEY,
  primary_dealer_id BIGINT NOT NULL REFERENCES dealer_organization(id) ON DELETE CASCADE,
  secondary_dealer_id BIGINT NOT NULL REFERENCES dealer_organization(id) ON DELETE CASCADE,
  itinerary_id BIGINT NOT NULL REFERENCES cruise_itinerary(id) ON DELETE CASCADE,
  cabin_id BIGINT NOT NULL REFERENCES cruise_cabin(id) ON DELETE CASCADE,
  offer_enabled BOOLEAN NOT NULL DEFAULT FALSE,
  offer_quantity INTEGER NOT NULL DEFAULT 0,
  offer_price NUMERIC(12, 2),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE (primary_dealer_id, secondary_dealer_id, itinerary_id, cabin_id),
  CHECK (offer_quantity >= 0),
  CHECK (offer_price IS NULL OR offer_price >= 0)
);

CREATE INDEX IF NOT EXISTS idx_secondary_offer_plan_primary_secondary_itinerary
  ON secondary_offer_plan(primary_dealer_id, secondary_dealer_id, itinerary_id);

CREATE INDEX IF NOT EXISTS idx_secondary_offer_plan_secondary_primary_itinerary
  ON secondary_offer_plan(secondary_dealer_id, primary_dealer_id, itinerary_id);

CREATE TABLE IF NOT EXISTS secondary_offer_plan_log (
  id BIGSERIAL PRIMARY KEY,
  primary_dealer_id BIGINT NOT NULL REFERENCES dealer_organization(id) ON DELETE CASCADE,
  secondary_dealer_id BIGINT NOT NULL REFERENCES dealer_organization(id) ON DELETE CASCADE,
  itinerary_id BIGINT NOT NULL REFERENCES cruise_itinerary(id) ON DELETE CASCADE,
  cabin_id BIGINT NOT NULL REFERENCES cruise_cabin(id) ON DELETE CASCADE,
  operator_user_id BIGINT REFERENCES user_account(id) ON DELETE SET NULL,
  before_offer_enabled BOOLEAN NOT NULL DEFAULT FALSE,
  after_offer_enabled BOOLEAN NOT NULL DEFAULT FALSE,
  before_offer_quantity INTEGER NOT NULL DEFAULT 0,
  after_offer_quantity INTEGER NOT NULL DEFAULT 0,
  before_offer_price NUMERIC(12, 2),
  after_offer_price NUMERIC(12, 2),
  reason TEXT NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CHECK (before_offer_quantity >= 0),
  CHECK (after_offer_quantity >= 0),
  CHECK (before_offer_price IS NULL OR before_offer_price >= 0),
  CHECK (after_offer_price IS NULL OR after_offer_price >= 0)
);

CREATE INDEX IF NOT EXISTS idx_secondary_offer_plan_log_scope
  ON secondary_offer_plan_log(primary_dealer_id, secondary_dealer_id, itinerary_id, created_at DESC);

CREATE INDEX IF NOT EXISTS idx_secondary_offer_plan_log_cabin
  ON secondary_offer_plan_log(cabin_id, created_at DESC);

INSERT INTO secondary_offer_plan (
  primary_dealer_id,
  secondary_dealer_id,
  itinerary_id,
  cabin_id,
  offer_enabled,
  offer_quantity,
  offer_price,
  created_at,
  updated_at
)
SELECT
  dr.primary_dealer_id,
  dr.secondary_dealer_id,
  di.itinerary_id,
  di.cabin_id,
  COALESCE(rule.visible_to_secondary, TRUE) AS offer_enabled,
  GREATEST(COALESCE(di.quantity, 0), 0) AS offer_quantity,
  COALESCE(wcp.amount, cc.base_price) AS offer_price,
  NOW(),
  NOW()
FROM dealer_relationship dr
INNER JOIN dealer_organization pd
  ON pd.id = dr.primary_dealer_id
 AND pd.dealer_type = 'primary'
 AND pd.status = 'active'
INNER JOIN dealer_organization sd
  ON sd.id = dr.secondary_dealer_id
 AND sd.dealer_type = 'secondary'
 AND sd.status = 'active'
INNER JOIN dealer_itinerary_inventory di
  ON di.dealer_organization_id = dr.primary_dealer_id
INNER JOIN cruise_cabin cc
  ON cc.id = di.cabin_id
LEFT JOIN dealer_procurement_rule rule
  ON rule.primary_dealer_id = dr.primary_dealer_id
 AND rule.itinerary_id = di.itinerary_id
 AND rule.cabin_id = di.cabin_id
LEFT JOIN workspace w
  ON w.owner_primary_dealer_id = dr.primary_dealer_id
 AND w.workspace_type = 'primary_runtime'
LEFT JOIN workspace_cabin_price wcp
  ON wcp.workspace_id = w.id
 AND wcp.cabin_id = di.cabin_id
 AND wcp.price_type = 'procurement_base'
WHERE dr.status = 'active'
ON CONFLICT (primary_dealer_id, secondary_dealer_id, itinerary_id, cabin_id)
DO UPDATE SET
  offer_enabled = EXCLUDED.offer_enabled,
  offer_quantity = EXCLUDED.offer_quantity,
  offer_price = EXCLUDED.offer_price,
  updated_at = NOW();
