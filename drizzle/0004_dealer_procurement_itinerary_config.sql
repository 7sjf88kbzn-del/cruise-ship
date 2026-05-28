ALTER TABLE dealer_procurement_rule
  ADD COLUMN IF NOT EXISTS visible_to_secondary BOOLEAN NOT NULL DEFAULT TRUE;

DELETE FROM dealer_procurement_rule
WHERE itinerary_id IS NULL OR cabin_id IS NULL;

ALTER TABLE dealer_procurement_rule
  DROP COLUMN IF EXISTS base_price;

ALTER TABLE dealer_procurement_rule
  DROP COLUMN IF EXISTS purchase_note;

DROP INDEX IF EXISTS uq_dealer_procurement_rule_default;
DROP INDEX IF EXISTS uq_dealer_procurement_rule_itinerary;
DROP INDEX IF EXISTS uq_dealer_procurement_rule_cabin;

ALTER TABLE dealer_procurement_rule
  DROP CONSTRAINT IF EXISTS dealer_procurement_rule_itinerary_cabin_required;

ALTER TABLE dealer_procurement_rule
  ADD CONSTRAINT dealer_procurement_rule_itinerary_cabin_required
  CHECK (itinerary_id IS NOT NULL AND cabin_id IS NOT NULL);

CREATE UNIQUE INDEX IF NOT EXISTS uq_dealer_procurement_rule_primary_itinerary_cabin
  ON dealer_procurement_rule(primary_dealer_id, itinerary_id, cabin_id);
