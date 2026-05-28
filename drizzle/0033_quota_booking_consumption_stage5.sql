CREATE TABLE IF NOT EXISTS dealer_quota_booking_allocation (
  id BIGSERIAL PRIMARY KEY,
  booking_application_id BIGINT NOT NULL REFERENCES booking_application(id) ON DELETE CASCADE,
  booking_cabin_id BIGINT REFERENCES booking_cabin(id) ON DELETE CASCADE,
  quota_balance_id BIGINT NOT NULL REFERENCES dealer_quota_balance(id) ON DELETE CASCADE,
  quota_source_ledger_id BIGINT NOT NULL REFERENCES dealer_quota_ledger(id) ON DELETE CASCADE,
  quantity INTEGER NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CHECK (quantity > 0)
);

CREATE INDEX IF NOT EXISTS idx_dealer_quota_booking_allocation_booking
  ON dealer_quota_booking_allocation(booking_application_id);
CREATE INDEX IF NOT EXISTS idx_dealer_quota_booking_allocation_balance
  ON dealer_quota_booking_allocation(quota_balance_id, booking_application_id);
CREATE INDEX IF NOT EXISTS idx_dealer_quota_booking_allocation_source
  ON dealer_quota_booking_allocation(quota_source_ledger_id, booking_application_id);
CREATE UNIQUE INDEX IF NOT EXISTS uq_dealer_quota_booking_allocation_booking_source
  ON dealer_quota_booking_allocation(
    booking_application_id,
    quota_source_ledger_id,
    COALESCE(booking_cabin_id, 0)
  );

INSERT INTO dealer_quota_booking_allocation (
  booking_application_id,
  booking_cabin_id,
  quota_balance_id,
  quota_source_ledger_id,
  quantity,
  created_at,
  updated_at
)
SELECT
  alloc.booking_application_id,
  alloc.booking_cabin_id,
  source_ledger.quota_balance_id,
  source_ledger.id,
  alloc.quantity,
  alloc.created_at,
  alloc.updated_at
FROM dealer_inventory_booking_allocation alloc
INNER JOIN booking_application b
  ON b.id = alloc.booking_application_id
 AND b.booking_source = 'secondary'
INNER JOIN dealer_inventory_lot lot
  ON lot.id = alloc.dealer_inventory_lot_id
INNER JOIN dealer_quota_ledger source_ledger
  ON source_ledger.legacy_inventory_lot_id = lot.id
 AND source_ledger.change_type = 'legacy_transfer_in'
LEFT JOIN dealer_quota_booking_allocation existing
  ON existing.booking_application_id = alloc.booking_application_id
 AND existing.quota_source_ledger_id = source_ledger.id
 AND COALESCE(existing.booking_cabin_id, 0) = COALESCE(alloc.booking_cabin_id, 0)
WHERE source_ledger.quota_balance_id IS NOT NULL
  AND existing.id IS NULL;
