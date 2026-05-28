CREATE TABLE IF NOT EXISTS workspace_inventory_pool (
  id BIGSERIAL PRIMARY KEY,
  workspace_id BIGINT NOT NULL REFERENCES workspace(id) ON DELETE CASCADE,
  itinerary_id BIGINT NOT NULL REFERENCES cruise_itinerary(id) ON DELETE CASCADE,
  cabin_id BIGINT NOT NULL REFERENCES cruise_cabin(id) ON DELETE CASCADE,
  total_quantity INTEGER NOT NULL DEFAULT 0,
  available_quantity INTEGER NOT NULL DEFAULT 0,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE (workspace_id, itinerary_id, cabin_id),
  CHECK (total_quantity >= 0),
  CHECK (available_quantity >= 0),
  CHECK (available_quantity <= total_quantity)
);

CREATE INDEX IF NOT EXISTS idx_workspace_inventory_pool_workspace
  ON workspace_inventory_pool(workspace_id, itinerary_id);

CREATE INDEX IF NOT EXISTS idx_workspace_inventory_pool_cabin
  ON workspace_inventory_pool(workspace_id, cabin_id);

CREATE TABLE IF NOT EXISTS workspace_inventory_lot (
  id BIGSERIAL PRIMARY KEY,
  workspace_id BIGINT NOT NULL REFERENCES workspace(id) ON DELETE CASCADE,
  pool_id BIGINT NOT NULL REFERENCES workspace_inventory_pool(id) ON DELETE CASCADE,
  source_workspace_id BIGINT REFERENCES workspace(id) ON DELETE SET NULL,
  procurement_application_id BIGINT REFERENCES dealer_procurement_application(id) ON DELETE SET NULL,
  legacy_inventory_lot_id BIGINT UNIQUE,
  external_ref VARCHAR(160) UNIQUE,
  itinerary_id BIGINT NOT NULL REFERENCES cruise_itinerary(id) ON DELETE CASCADE,
  cabin_id BIGINT NOT NULL REFERENCES cruise_cabin(id) ON DELETE CASCADE,
  lot_type VARCHAR(40) NOT NULL,
  quantity INTEGER NOT NULL,
  remaining_quantity INTEGER NOT NULL,
  unit_price NUMERIC(14, 2) NOT NULL DEFAULT 0,
  acquired_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  created_by_user_id BIGINT REFERENCES user_account(id) ON DELETE SET NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CHECK (lot_type IN ('legacy_primary_seed', 'primary_import', 'secondary_transfer')),
  CHECK (quantity > 0),
  CHECK (remaining_quantity >= 0),
  CHECK (remaining_quantity <= quantity),
  CHECK (unit_price >= 0)
);

CREATE INDEX IF NOT EXISTS idx_workspace_inventory_lot_workspace
  ON workspace_inventory_lot(workspace_id, itinerary_id, acquired_at DESC);

CREATE INDEX IF NOT EXISTS idx_workspace_inventory_lot_pool
  ON workspace_inventory_lot(pool_id);

CREATE INDEX IF NOT EXISTS idx_workspace_inventory_lot_procurement_application
  ON workspace_inventory_lot(procurement_application_id);

CREATE TABLE IF NOT EXISTS workspace_inventory_txn (
  id BIGSERIAL PRIMARY KEY,
  workspace_id BIGINT NOT NULL REFERENCES workspace(id) ON DELETE CASCADE,
  pool_id BIGINT REFERENCES workspace_inventory_pool(id) ON DELETE SET NULL,
  lot_id BIGINT REFERENCES workspace_inventory_lot(id) ON DELETE SET NULL,
  counterparty_workspace_id BIGINT REFERENCES workspace(id) ON DELETE SET NULL,
  procurement_application_id BIGINT REFERENCES dealer_procurement_application(id) ON DELETE SET NULL,
  booking_application_id BIGINT REFERENCES booking_application(id) ON DELETE SET NULL,
  legacy_inventory_txn_id BIGINT UNIQUE,
  external_ref VARCHAR(160) UNIQUE,
  itinerary_id BIGINT NOT NULL REFERENCES cruise_itinerary(id) ON DELETE CASCADE,
  cabin_id BIGINT NOT NULL REFERENCES cruise_cabin(id) ON DELETE CASCADE,
  transaction_type VARCHAR(40) NOT NULL,
  quantity INTEGER NOT NULL,
  delta_total_quantity INTEGER NOT NULL DEFAULT 0,
  delta_available_quantity INTEGER NOT NULL DEFAULT 0,
  unit_price NUMERIC(14, 2) NOT NULL DEFAULT 0,
  remark TEXT,
  created_by_user_id BIGINT REFERENCES user_account(id) ON DELETE SET NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CHECK (transaction_type IN (
    'legacy_backfill_in',
    'legacy_backfill_lock',
    'primary_import_in',
    'primary_transfer_out',
    'secondary_transfer_in',
    'secondary_booking_lock',
    'secondary_booking_release'
  )),
  CHECK (quantity > 0),
  CHECK (unit_price >= 0)
);

CREATE INDEX IF NOT EXISTS idx_workspace_inventory_txn_workspace
  ON workspace_inventory_txn(workspace_id, created_at DESC);

CREATE INDEX IF NOT EXISTS idx_workspace_inventory_txn_procurement_application
  ON workspace_inventory_txn(procurement_application_id);

CREATE INDEX IF NOT EXISTS idx_workspace_inventory_txn_booking_application
  ON workspace_inventory_txn(booking_application_id);

INSERT INTO workspace_inventory_pool (
  workspace_id,
  itinerary_id,
  cabin_id,
  total_quantity,
  available_quantity
)
SELECT
  w.id,
  di.itinerary_id,
  di.cabin_id,
  di.quantity,
  di.quantity
FROM dealer_itinerary_inventory di
INNER JOIN dealer_organization d
  ON d.id = di.dealer_organization_id
 AND d.dealer_type = 'primary'
INNER JOIN workspace w
  ON w.workspace_type = 'primary_runtime'
 AND w.owner_primary_dealer_id = di.dealer_organization_id
WHERE di.quantity > 0
ON CONFLICT (workspace_id, itinerary_id, cabin_id)
DO NOTHING;

INSERT INTO workspace_inventory_lot (
  workspace_id,
  pool_id,
  source_workspace_id,
  procurement_application_id,
  legacy_inventory_lot_id,
  external_ref,
  itinerary_id,
  cabin_id,
  lot_type,
  quantity,
  remaining_quantity,
  unit_price,
  acquired_at
)
SELECT
  w.id,
  p.id,
  NULL,
  NULL,
  NULL,
  'legacy-primary:' || w.id::text || ':' || di.itinerary_id::text || ':' || di.cabin_id::text,
  di.itinerary_id,
  di.cabin_id,
  'legacy_primary_seed',
  di.quantity,
  di.quantity,
  COALESCE(wcp.amount, cc.base_price, 0),
  NOW()
FROM dealer_itinerary_inventory di
INNER JOIN dealer_organization d
  ON d.id = di.dealer_organization_id
 AND d.dealer_type = 'primary'
INNER JOIN workspace w
  ON w.workspace_type = 'primary_runtime'
 AND w.owner_primary_dealer_id = di.dealer_organization_id
INNER JOIN workspace_inventory_pool p
  ON p.workspace_id = w.id
 AND p.itinerary_id = di.itinerary_id
 AND p.cabin_id = di.cabin_id
LEFT JOIN workspace_cabin_price wcp
  ON wcp.workspace_id = w.id
 AND wcp.cabin_id = di.cabin_id
 AND wcp.price_type = 'procurement_base'
LEFT JOIN cruise_cabin cc ON cc.id = di.cabin_id
WHERE di.quantity > 0
ON CONFLICT (external_ref)
DO NOTHING;

INSERT INTO workspace_inventory_txn (
  workspace_id,
  pool_id,
  lot_id,
  counterparty_workspace_id,
  procurement_application_id,
  booking_application_id,
  external_ref,
  itinerary_id,
  cabin_id,
  transaction_type,
  quantity,
  delta_total_quantity,
  delta_available_quantity,
  unit_price,
  remark,
  created_at
)
SELECT
  w.id,
  p.id,
  lot.id,
  NULL,
  NULL,
  NULL,
  'legacy-primary-in:' || w.id::text || ':' || di.itinerary_id::text || ':' || di.cabin_id::text,
  di.itinerary_id,
  di.cabin_id,
  'legacy_backfill_in',
  di.quantity,
  di.quantity,
  di.quantity,
  COALESCE(wcp.amount, cc.base_price, 0),
  'workspace inventory backfill from dealer_itinerary_inventory',
  NOW()
FROM dealer_itinerary_inventory di
INNER JOIN dealer_organization d
  ON d.id = di.dealer_organization_id
 AND d.dealer_type = 'primary'
INNER JOIN workspace w
  ON w.workspace_type = 'primary_runtime'
 AND w.owner_primary_dealer_id = di.dealer_organization_id
INNER JOIN workspace_inventory_pool p
  ON p.workspace_id = w.id
 AND p.itinerary_id = di.itinerary_id
 AND p.cabin_id = di.cabin_id
INNER JOIN workspace_inventory_lot lot
  ON lot.workspace_id = w.id
 AND lot.external_ref = 'legacy-primary:' || w.id::text || ':' || di.itinerary_id::text || ':' || di.cabin_id::text
LEFT JOIN workspace_cabin_price wcp
  ON wcp.workspace_id = w.id
 AND wcp.cabin_id = di.cabin_id
 AND wcp.price_type = 'procurement_base'
LEFT JOIN cruise_cabin cc ON cc.id = di.cabin_id
WHERE di.quantity > 0
ON CONFLICT (external_ref)
DO NOTHING;

INSERT INTO workspace_inventory_pool (
  workspace_id,
  itinerary_id,
  cabin_id,
  total_quantity,
  available_quantity
)
SELECT
  sw.id,
  lot.itinerary_id,
  lot.cabin_id,
  COALESCE(SUM(lot.quantity), 0),
  COALESCE(SUM(lot.remaining_quantity), 0)
FROM dealer_inventory_lot lot
INNER JOIN workspace sw
  ON sw.workspace_type = 'secondary_runtime'
 AND sw.owner_primary_dealer_id = lot.source_primary_dealer_id
 AND sw.owner_secondary_dealer_id = lot.dealer_organization_id
GROUP BY sw.id, lot.itinerary_id, lot.cabin_id
ON CONFLICT (workspace_id, itinerary_id, cabin_id)
DO UPDATE SET
  total_quantity = EXCLUDED.total_quantity,
  available_quantity = EXCLUDED.available_quantity,
  updated_at = NOW();

INSERT INTO workspace_inventory_lot (
  workspace_id,
  pool_id,
  source_workspace_id,
  procurement_application_id,
  legacy_inventory_lot_id,
  external_ref,
  itinerary_id,
  cabin_id,
  lot_type,
  quantity,
  remaining_quantity,
  unit_price,
  acquired_at,
  created_by_user_id,
  created_at,
  updated_at
)
SELECT
  sw.id,
  p.id,
  pw.id,
  lot.procurement_application_id,
  lot.id,
  'legacy-secondary:' || lot.id::text,
  lot.itinerary_id,
  lot.cabin_id,
  'secondary_transfer',
  lot.quantity,
  lot.remaining_quantity,
  lot.unit_price,
  lot.acquired_at,
  lot.created_by_user_id,
  lot.created_at,
  lot.updated_at
FROM dealer_inventory_lot lot
INNER JOIN workspace sw
  ON sw.workspace_type = 'secondary_runtime'
 AND sw.owner_primary_dealer_id = lot.source_primary_dealer_id
 AND sw.owner_secondary_dealer_id = lot.dealer_organization_id
LEFT JOIN workspace pw
  ON pw.workspace_type = 'primary_runtime'
 AND pw.owner_primary_dealer_id = lot.source_primary_dealer_id
INNER JOIN workspace_inventory_pool p
  ON p.workspace_id = sw.id
 AND p.itinerary_id = lot.itinerary_id
 AND p.cabin_id = lot.cabin_id
ON CONFLICT (legacy_inventory_lot_id)
DO NOTHING;
