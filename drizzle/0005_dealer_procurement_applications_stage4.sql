CREATE TABLE IF NOT EXISTS dealer_procurement_application (
  id BIGSERIAL PRIMARY KEY,
  application_no VARCHAR(40) NOT NULL UNIQUE,
  primary_dealer_id BIGINT NOT NULL REFERENCES dealer_organization(id) ON DELETE CASCADE,
  secondary_dealer_id BIGINT NOT NULL REFERENCES dealer_organization(id) ON DELETE CASCADE,
  itinerary_id BIGINT NOT NULL REFERENCES cruise_itinerary(id) ON DELETE CASCADE,
  cabin_id BIGINT NOT NULL REFERENCES cruise_cabin(id) ON DELETE CASCADE,
  quantity INTEGER NOT NULL,
  purchase_mode VARCHAR(20) NOT NULL,
  base_price NUMERIC(14, 2) NOT NULL,
  requested_price NUMERIC(14, 2) NOT NULL,
  discount_reason TEXT,
  status VARCHAR(20) NOT NULL DEFAULT 'pending',
  review_comment TEXT,
  reviewed_by_user_id BIGINT REFERENCES user_account(id) ON DELETE SET NULL,
  reviewed_at TIMESTAMPTZ,
  source_application_id BIGINT REFERENCES dealer_procurement_application(id) ON DELETE SET NULL,
  created_by_user_id BIGINT NOT NULL REFERENCES user_account(id),
  submitted_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CHECK (quantity > 0),
  CHECK (purchase_mode IN ('base', 'discount')),
  CHECK (status IN ('pending', 'approved', 'rejected', 'transferred')),
  CHECK (base_price >= 0),
  CHECK (requested_price >= 0)
);

CREATE INDEX IF NOT EXISTS idx_dealer_procurement_application_primary
  ON dealer_procurement_application(primary_dealer_id);

CREATE INDEX IF NOT EXISTS idx_dealer_procurement_application_secondary
  ON dealer_procurement_application(secondary_dealer_id);

CREATE INDEX IF NOT EXISTS idx_dealer_procurement_application_itinerary
  ON dealer_procurement_application(itinerary_id);

CREATE INDEX IF NOT EXISTS idx_dealer_procurement_application_cabin
  ON dealer_procurement_application(cabin_id);

CREATE INDEX IF NOT EXISTS idx_dealer_procurement_application_status
  ON dealer_procurement_application(status);

CREATE INDEX IF NOT EXISTS idx_dealer_procurement_application_secondary_status
  ON dealer_procurement_application(secondary_dealer_id, status);

CREATE INDEX IF NOT EXISTS idx_dealer_procurement_application_primary_status
  ON dealer_procurement_application(primary_dealer_id, status);

CREATE INDEX IF NOT EXISTS idx_dealer_procurement_application_submitted_at
  ON dealer_procurement_application(submitted_at DESC);
