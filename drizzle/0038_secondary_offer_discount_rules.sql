ALTER TABLE secondary_offer_plan
  ADD COLUMN IF NOT EXISTS allow_discount_request BOOLEAN NOT NULL DEFAULT FALSE,
  ADD COLUMN IF NOT EXISTS discount_reason_required BOOLEAN NOT NULL DEFAULT FALSE;

ALTER TABLE secondary_offer_plan
  DROP CONSTRAINT IF EXISTS secondary_offer_plan_discount_reason_requires_discount_request;

ALTER TABLE secondary_offer_plan
  ADD CONSTRAINT secondary_offer_plan_discount_reason_requires_discount_request
  CHECK (NOT discount_reason_required OR allow_discount_request);

ALTER TABLE secondary_offer_plan_log
  ADD COLUMN IF NOT EXISTS before_allow_discount_request BOOLEAN NOT NULL DEFAULT FALSE,
  ADD COLUMN IF NOT EXISTS after_allow_discount_request BOOLEAN NOT NULL DEFAULT FALSE,
  ADD COLUMN IF NOT EXISTS before_discount_reason_required BOOLEAN NOT NULL DEFAULT FALSE,
  ADD COLUMN IF NOT EXISTS after_discount_reason_required BOOLEAN NOT NULL DEFAULT FALSE;

ALTER TABLE secondary_offer_plan_log
  DROP CONSTRAINT IF EXISTS secondary_offer_plan_log_before_discount_reason_requires_discount_request;

ALTER TABLE secondary_offer_plan_log
  ADD CONSTRAINT secondary_offer_plan_log_before_discount_reason_requires_discount_request
  CHECK (NOT before_discount_reason_required OR before_allow_discount_request);

ALTER TABLE secondary_offer_plan_log
  DROP CONSTRAINT IF EXISTS secondary_offer_plan_log_after_discount_reason_requires_discount_request;

ALTER TABLE secondary_offer_plan_log
  ADD CONSTRAINT secondary_offer_plan_log_after_discount_reason_requires_discount_request
  CHECK (NOT after_discount_reason_required OR after_allow_discount_request);

UPDATE secondary_offer_plan sop
SET
  allow_discount_request = COALESCE(rule.allow_discount_request, FALSE),
  discount_reason_required = CASE
    WHEN COALESCE(rule.allow_discount_request, FALSE)
      THEN COALESCE(rule.discount_reason_required, FALSE)
    ELSE FALSE
  END
FROM dealer_procurement_rule rule
WHERE rule.primary_dealer_id = sop.primary_dealer_id
  AND rule.itinerary_id = sop.itinerary_id
  AND rule.cabin_id = sop.cabin_id;
