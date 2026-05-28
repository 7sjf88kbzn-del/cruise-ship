CREATE TABLE IF NOT EXISTS dealer_quota_balance (
  id BIGSERIAL PRIMARY KEY,
  primary_dealer_id BIGINT NOT NULL REFERENCES dealer_organization(id) ON DELETE CASCADE,
  secondary_dealer_id BIGINT NOT NULL REFERENCES dealer_organization(id) ON DELETE CASCADE,
  itinerary_id BIGINT NOT NULL REFERENCES cruise_itinerary(id) ON DELETE CASCADE,
  cabin_id BIGINT NOT NULL REFERENCES cruise_cabin(id) ON DELETE CASCADE,
  approved_quantity INTEGER NOT NULL DEFAULT 0,
  occupied_quantity INTEGER NOT NULL DEFAULT 0,
  remaining_quantity INTEGER NOT NULL DEFAULT 0,
  latest_granted_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE (primary_dealer_id, secondary_dealer_id, itinerary_id, cabin_id),
  CHECK (approved_quantity >= 0),
  CHECK (occupied_quantity >= 0),
  CHECK (remaining_quantity >= 0),
  CHECK (approved_quantity - occupied_quantity = remaining_quantity)
);

CREATE INDEX IF NOT EXISTS idx_dealer_quota_balance_secondary
  ON dealer_quota_balance(secondary_dealer_id, primary_dealer_id, itinerary_id);
CREATE INDEX IF NOT EXISTS idx_dealer_quota_balance_primary
  ON dealer_quota_balance(primary_dealer_id, secondary_dealer_id, itinerary_id);
CREATE INDEX IF NOT EXISTS idx_dealer_quota_balance_itinerary_cabin
  ON dealer_quota_balance(itinerary_id, cabin_id);

CREATE TABLE IF NOT EXISTS dealer_quota_ledger (
  id BIGSERIAL PRIMARY KEY,
  quota_balance_id BIGINT REFERENCES dealer_quota_balance(id) ON DELETE SET NULL,
  primary_dealer_id BIGINT NOT NULL REFERENCES dealer_organization(id) ON DELETE CASCADE,
  secondary_dealer_id BIGINT NOT NULL REFERENCES dealer_organization(id) ON DELETE CASCADE,
  itinerary_id BIGINT NOT NULL REFERENCES cruise_itinerary(id) ON DELETE CASCADE,
  cabin_id BIGINT NOT NULL REFERENCES cruise_cabin(id) ON DELETE CASCADE,
  quota_request_id BIGINT REFERENCES dealer_quota_request(id) ON DELETE SET NULL,
  quota_request_item_id BIGINT REFERENCES dealer_procurement_application(id) ON DELETE SET NULL,
  quota_request_no VARCHAR(40),
  legacy_inventory_lot_id BIGINT REFERENCES dealer_inventory_lot(id) ON DELETE SET NULL,
  change_type VARCHAR(40) NOT NULL,
  delta_approved_quantity INTEGER NOT NULL DEFAULT 0,
  delta_occupied_quantity INTEGER NOT NULL DEFAULT 0,
  delta_remaining_quantity INTEGER NOT NULL DEFAULT 0,
  unit_price NUMERIC(14, 2) NOT NULL DEFAULT 0,
  note TEXT,
  created_by_user_id BIGINT REFERENCES user_account(id) ON DELETE SET NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CHECK (change_type IN ('legacy_transfer_in', 'approval_in', 'booking_hold', 'booking_release', 'booking_consume', 'manual_adjustment')),
  CHECK (unit_price >= 0),
  CHECK (delta_approved_quantity - delta_occupied_quantity = delta_remaining_quantity),
  CHECK (
    delta_approved_quantity <> 0
    OR delta_occupied_quantity <> 0
    OR delta_remaining_quantity <> 0
  )
);

CREATE INDEX IF NOT EXISTS idx_dealer_quota_ledger_balance
  ON dealer_quota_ledger(quota_balance_id, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_dealer_quota_ledger_secondary
  ON dealer_quota_ledger(secondary_dealer_id, primary_dealer_id, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_dealer_quota_ledger_request
  ON dealer_quota_ledger(quota_request_id, created_at DESC);
CREATE UNIQUE INDEX IF NOT EXISTS uq_dealer_quota_ledger_legacy_lot
  ON dealer_quota_ledger(legacy_inventory_lot_id)
  WHERE legacy_inventory_lot_id IS NOT NULL;
CREATE UNIQUE INDEX IF NOT EXISTS uq_dealer_quota_ledger_approval_item
  ON dealer_quota_ledger(quota_request_item_id)
  WHERE change_type = 'approval_in' AND quota_request_item_id IS NOT NULL;

CREATE TABLE IF NOT EXISTS workspace_quota_balance (
  id BIGSERIAL PRIMARY KEY,
  workspace_id BIGINT NOT NULL REFERENCES workspace(id) ON DELETE CASCADE,
  counterparty_workspace_id BIGINT REFERENCES workspace(id) ON DELETE SET NULL,
  legacy_quota_balance_id BIGINT UNIQUE REFERENCES dealer_quota_balance(id) ON DELETE SET NULL,
  primary_dealer_id BIGINT NOT NULL REFERENCES dealer_organization(id) ON DELETE CASCADE,
  secondary_dealer_id BIGINT NOT NULL REFERENCES dealer_organization(id) ON DELETE CASCADE,
  itinerary_id BIGINT NOT NULL REFERENCES cruise_itinerary(id) ON DELETE CASCADE,
  cabin_id BIGINT NOT NULL REFERENCES cruise_cabin(id) ON DELETE CASCADE,
  approved_quantity INTEGER NOT NULL DEFAULT 0,
  occupied_quantity INTEGER NOT NULL DEFAULT 0,
  remaining_quantity INTEGER NOT NULL DEFAULT 0,
  latest_granted_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE (workspace_id, itinerary_id, cabin_id),
  CHECK (approved_quantity >= 0),
  CHECK (occupied_quantity >= 0),
  CHECK (remaining_quantity >= 0),
  CHECK (approved_quantity - occupied_quantity = remaining_quantity)
);

CREATE INDEX IF NOT EXISTS idx_workspace_quota_balance_workspace
  ON workspace_quota_balance(workspace_id, itinerary_id);
CREATE INDEX IF NOT EXISTS idx_workspace_quota_balance_secondary
  ON workspace_quota_balance(secondary_dealer_id, primary_dealer_id, itinerary_id);

CREATE TABLE IF NOT EXISTS workspace_quota_ledger (
  id BIGSERIAL PRIMARY KEY,
  workspace_id BIGINT NOT NULL REFERENCES workspace(id) ON DELETE CASCADE,
  quota_balance_id BIGINT REFERENCES workspace_quota_balance(id) ON DELETE SET NULL,
  counterparty_workspace_id BIGINT REFERENCES workspace(id) ON DELETE SET NULL,
  legacy_quota_ledger_id BIGINT UNIQUE REFERENCES dealer_quota_ledger(id) ON DELETE SET NULL,
  primary_dealer_id BIGINT NOT NULL REFERENCES dealer_organization(id) ON DELETE CASCADE,
  secondary_dealer_id BIGINT NOT NULL REFERENCES dealer_organization(id) ON DELETE CASCADE,
  itinerary_id BIGINT NOT NULL REFERENCES cruise_itinerary(id) ON DELETE CASCADE,
  cabin_id BIGINT NOT NULL REFERENCES cruise_cabin(id) ON DELETE CASCADE,
  quota_request_id BIGINT REFERENCES dealer_quota_request(id) ON DELETE SET NULL,
  quota_request_item_id BIGINT REFERENCES dealer_procurement_application(id) ON DELETE SET NULL,
  quota_request_no VARCHAR(40),
  change_type VARCHAR(40) NOT NULL,
  delta_approved_quantity INTEGER NOT NULL DEFAULT 0,
  delta_occupied_quantity INTEGER NOT NULL DEFAULT 0,
  delta_remaining_quantity INTEGER NOT NULL DEFAULT 0,
  unit_price NUMERIC(14, 2) NOT NULL DEFAULT 0,
  note TEXT,
  created_by_user_id BIGINT REFERENCES user_account(id) ON DELETE SET NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CHECK (change_type IN ('legacy_transfer_in', 'approval_in', 'booking_hold', 'booking_release', 'booking_consume', 'manual_adjustment')),
  CHECK (unit_price >= 0),
  CHECK (delta_approved_quantity - delta_occupied_quantity = delta_remaining_quantity),
  CHECK (
    delta_approved_quantity <> 0
    OR delta_occupied_quantity <> 0
    OR delta_remaining_quantity <> 0
  )
);

CREATE INDEX IF NOT EXISTS idx_workspace_quota_ledger_workspace
  ON workspace_quota_ledger(workspace_id, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_workspace_quota_ledger_balance
  ON workspace_quota_ledger(quota_balance_id, created_at DESC);

INSERT INTO dealer_quota_ledger (
  primary_dealer_id,
  secondary_dealer_id,
  itinerary_id,
  cabin_id,
  quota_request_id,
  quota_request_item_id,
  quota_request_no,
  legacy_inventory_lot_id,
  change_type,
  delta_approved_quantity,
  delta_occupied_quantity,
  delta_remaining_quantity,
  unit_price,
  note,
  created_by_user_id,
  created_at,
  updated_at
)
SELECT
  lot.source_primary_dealer_id,
  lot.dealer_organization_id,
  lot.itinerary_id,
  lot.cabin_id,
  app.quota_request_id,
  app.id,
  COALESCE(qr.request_no, app.application_no),
  lot.id,
  'legacy_transfer_in',
  lot.quantity,
  lot.quantity - lot.remaining_quantity,
  lot.remaining_quantity,
  COALESCE(lot.unit_price, 0),
  'Backfilled from historical transferred inventory',
  lot.created_by_user_id,
  lot.acquired_at,
  lot.updated_at
FROM dealer_inventory_lot lot
INNER JOIN dealer_procurement_application app ON app.id = lot.procurement_application_id
LEFT JOIN dealer_quota_request qr ON qr.id = app.quota_request_id
LEFT JOIN dealer_quota_ledger existing ON existing.legacy_inventory_lot_id = lot.id
WHERE existing.id IS NULL;

INSERT INTO dealer_quota_ledger (
  primary_dealer_id,
  secondary_dealer_id,
  itinerary_id,
  cabin_id,
  quota_request_id,
  quota_request_item_id,
  quota_request_no,
  change_type,
  delta_approved_quantity,
  delta_occupied_quantity,
  delta_remaining_quantity,
  unit_price,
  note,
  created_by_user_id,
  created_at,
  updated_at
)
SELECT
  app.primary_dealer_id,
  app.secondary_dealer_id,
  app.itinerary_id,
  app.cabin_id,
  qr.id,
  app.id,
  qr.request_no,
  'approval_in',
  app.quantity,
  0,
  app.quantity,
  COALESCE(app.requested_price, app.base_price, 0),
  qr.review_comment,
  qr.reviewed_by_user_id,
  COALESCE(qr.reviewed_at, app.reviewed_at, app.updated_at, NOW()),
  COALESCE(app.updated_at, NOW())
FROM dealer_procurement_application app
INNER JOIN dealer_quota_request qr ON qr.id = app.quota_request_id
LEFT JOIN dealer_inventory_lot lot ON lot.procurement_application_id = app.id
LEFT JOIN dealer_quota_ledger existing
  ON existing.quota_request_item_id = app.id
 AND existing.change_type = 'approval_in'
WHERE app.status = 'approved'
  AND qr.request_no LIKE 'DQR%'
  AND lot.id IS NULL
  AND existing.id IS NULL;

INSERT INTO dealer_quota_balance (
  primary_dealer_id,
  secondary_dealer_id,
  itinerary_id,
  cabin_id,
  approved_quantity,
  occupied_quantity,
  remaining_quantity,
  latest_granted_at,
  created_at,
  updated_at
)
SELECT
  ledger.primary_dealer_id,
  ledger.secondary_dealer_id,
  ledger.itinerary_id,
  ledger.cabin_id,
  COALESCE(SUM(ledger.delta_approved_quantity), 0) AS approved_quantity,
  COALESCE(SUM(ledger.delta_occupied_quantity), 0) AS occupied_quantity,
  COALESCE(SUM(ledger.delta_remaining_quantity), 0) AS remaining_quantity,
  MAX(ledger.created_at) AS latest_granted_at,
  MIN(ledger.created_at) AS created_at,
  NOW() AS updated_at
FROM dealer_quota_ledger ledger
GROUP BY
  ledger.primary_dealer_id,
  ledger.secondary_dealer_id,
  ledger.itinerary_id,
  ledger.cabin_id
ON CONFLICT (primary_dealer_id, secondary_dealer_id, itinerary_id, cabin_id)
DO UPDATE SET
  approved_quantity = EXCLUDED.approved_quantity,
  occupied_quantity = EXCLUDED.occupied_quantity,
  remaining_quantity = EXCLUDED.remaining_quantity,
  latest_granted_at = EXCLUDED.latest_granted_at,
  updated_at = NOW();

UPDATE dealer_quota_ledger ledger
SET quota_balance_id = balance.id
FROM dealer_quota_balance balance
WHERE balance.primary_dealer_id = ledger.primary_dealer_id
  AND balance.secondary_dealer_id = ledger.secondary_dealer_id
  AND balance.itinerary_id = ledger.itinerary_id
  AND balance.cabin_id = ledger.cabin_id
  AND ledger.quota_balance_id IS DISTINCT FROM balance.id;

INSERT INTO workspace_quota_balance (
  workspace_id,
  counterparty_workspace_id,
  legacy_quota_balance_id,
  primary_dealer_id,
  secondary_dealer_id,
  itinerary_id,
  cabin_id,
  approved_quantity,
  occupied_quantity,
  remaining_quantity,
  latest_granted_at,
  created_at,
  updated_at
)
SELECT
  sw.id AS workspace_id,
  pw.id AS counterparty_workspace_id,
  balance.id AS legacy_quota_balance_id,
  balance.primary_dealer_id,
  balance.secondary_dealer_id,
  balance.itinerary_id,
  balance.cabin_id,
  balance.approved_quantity,
  balance.occupied_quantity,
  balance.remaining_quantity,
  balance.latest_granted_at,
  balance.created_at,
  NOW() AS updated_at
FROM dealer_quota_balance balance
INNER JOIN workspace sw
  ON sw.workspace_type = 'secondary_runtime'
 AND sw.owner_primary_dealer_id = balance.primary_dealer_id
 AND sw.owner_secondary_dealer_id = balance.secondary_dealer_id
 AND sw.status = 'active'
LEFT JOIN workspace pw
  ON pw.workspace_type = 'primary_runtime'
 AND pw.owner_primary_dealer_id = balance.primary_dealer_id
 AND pw.status = 'active'
ON CONFLICT (workspace_id, itinerary_id, cabin_id)
DO UPDATE SET
  counterparty_workspace_id = EXCLUDED.counterparty_workspace_id,
  legacy_quota_balance_id = EXCLUDED.legacy_quota_balance_id,
  approved_quantity = EXCLUDED.approved_quantity,
  occupied_quantity = EXCLUDED.occupied_quantity,
  remaining_quantity = EXCLUDED.remaining_quantity,
  latest_granted_at = EXCLUDED.latest_granted_at,
  updated_at = NOW();

INSERT INTO workspace_quota_ledger (
  workspace_id,
  quota_balance_id,
  counterparty_workspace_id,
  legacy_quota_ledger_id,
  primary_dealer_id,
  secondary_dealer_id,
  itinerary_id,
  cabin_id,
  quota_request_id,
  quota_request_item_id,
  quota_request_no,
  change_type,
  delta_approved_quantity,
  delta_occupied_quantity,
  delta_remaining_quantity,
  unit_price,
  note,
  created_by_user_id,
  created_at,
  updated_at
)
SELECT
  sw.id AS workspace_id,
  wqb.id AS quota_balance_id,
  wqb.counterparty_workspace_id,
  ledger.id AS legacy_quota_ledger_id,
  ledger.primary_dealer_id,
  ledger.secondary_dealer_id,
  ledger.itinerary_id,
  ledger.cabin_id,
  ledger.quota_request_id,
  ledger.quota_request_item_id,
  ledger.quota_request_no,
  ledger.change_type,
  ledger.delta_approved_quantity,
  ledger.delta_occupied_quantity,
  ledger.delta_remaining_quantity,
  ledger.unit_price,
  ledger.note,
  ledger.created_by_user_id,
  ledger.created_at,
  ledger.updated_at
FROM dealer_quota_ledger ledger
INNER JOIN workspace sw
  ON sw.workspace_type = 'secondary_runtime'
 AND sw.owner_primary_dealer_id = ledger.primary_dealer_id
 AND sw.owner_secondary_dealer_id = ledger.secondary_dealer_id
 AND sw.status = 'active'
INNER JOIN workspace_quota_balance wqb
  ON wqb.workspace_id = sw.id
 AND wqb.legacy_quota_balance_id = ledger.quota_balance_id
ON CONFLICT (legacy_quota_ledger_id)
DO UPDATE SET
  quota_balance_id = EXCLUDED.quota_balance_id,
  counterparty_workspace_id = EXCLUDED.counterparty_workspace_id,
  quota_request_id = EXCLUDED.quota_request_id,
  quota_request_item_id = EXCLUDED.quota_request_item_id,
  quota_request_no = EXCLUDED.quota_request_no,
  change_type = EXCLUDED.change_type,
  delta_approved_quantity = EXCLUDED.delta_approved_quantity,
  delta_occupied_quantity = EXCLUDED.delta_occupied_quantity,
  delta_remaining_quantity = EXCLUDED.delta_remaining_quantity,
  unit_price = EXCLUDED.unit_price,
  note = EXCLUDED.note,
  created_by_user_id = EXCLUDED.created_by_user_id,
  created_at = EXCLUDED.created_at,
  updated_at = EXCLUDED.updated_at;
