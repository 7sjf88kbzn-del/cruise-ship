ALTER TABLE dealer_relationship
  ADD COLUMN IF NOT EXISTS partner_contact_name VARCHAR(80),
  ADD COLUMN IF NOT EXISTS partner_contact_phone VARCHAR(40),
  ADD COLUMN IF NOT EXISTS partner_contact_email VARCHAR(120);

UPDATE dealer_relationship dr
SET
  partner_contact_name = COALESCE(dr.partner_contact_name, d.contact_name),
  partner_contact_phone = COALESCE(dr.partner_contact_phone, d.contact_phone),
  partner_contact_email = COALESCE(dr.partner_contact_email, d.contact_email)
FROM dealer_organization d
WHERE d.id = dr.secondary_dealer_id;

CREATE TABLE IF NOT EXISTS dealer_procurement_rule (
  id BIGSERIAL PRIMARY KEY,
  primary_dealer_id BIGINT NOT NULL REFERENCES dealer_organization(id) ON DELETE CASCADE,
  itinerary_id BIGINT REFERENCES cruise_itinerary(id) ON DELETE CASCADE,
  cabin_id BIGINT REFERENCES cruise_cabin(id) ON DELETE CASCADE,
  base_price NUMERIC(12, 2),
  allow_discount_request BOOLEAN NOT NULL DEFAULT FALSE,
  discount_reason_required BOOLEAN NOT NULL DEFAULT FALSE,
  purchase_note TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CHECK (cabin_id IS NULL OR itinerary_id IS NOT NULL)
);

CREATE INDEX IF NOT EXISTS idx_dealer_procurement_rule_primary
  ON dealer_procurement_rule(primary_dealer_id);

CREATE INDEX IF NOT EXISTS idx_dealer_procurement_rule_itinerary
  ON dealer_procurement_rule(itinerary_id);

CREATE INDEX IF NOT EXISTS idx_dealer_procurement_rule_cabin
  ON dealer_procurement_rule(cabin_id);

CREATE UNIQUE INDEX IF NOT EXISTS uq_dealer_procurement_rule_default
  ON dealer_procurement_rule(primary_dealer_id)
  WHERE itinerary_id IS NULL AND cabin_id IS NULL;

CREATE UNIQUE INDEX IF NOT EXISTS uq_dealer_procurement_rule_itinerary
  ON dealer_procurement_rule(primary_dealer_id, itinerary_id)
  WHERE itinerary_id IS NOT NULL AND cabin_id IS NULL;

CREATE UNIQUE INDEX IF NOT EXISTS uq_dealer_procurement_rule_cabin
  ON dealer_procurement_rule(primary_dealer_id, itinerary_id, cabin_id)
  WHERE itinerary_id IS NOT NULL AND cabin_id IS NOT NULL;
