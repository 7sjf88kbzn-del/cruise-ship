-- Reset test/business data while preserving:
--   1. user / session / role / permission data
--   2. dealer_organization
-- Finalize inventory model by removing BL / Buyout / FIT channel structures.

UPDATE user_account
SET company_id = NULL
WHERE company_id IS NOT NULL;

DO $$
DECLARE
  target_tables text[] := ARRAY[
    'workspace_sync_event',
    'workspace_customer_payment_link',
    'workspace_customer_payment',
    'workspace_cruise_remittance',
    'workspace_order_receipt',
    'workspace_order_confirmation',
    'workspace_booking_inbox',
    'workspace_booking_request',
    'workspace_procurement_receipt',
    'workspace_procurement_inbox',
    'workspace_procurement_request',
    'workspace_inventory_txn',
    'workspace_inventory_lot',
    'workspace_inventory_pool',
    'workspace_cabin_price',
    'workspace_cabin',
    'workspace_itinerary',
    'workspace_route',
    'workspace_cruise',
    'user_workspace_membership',
    'workspace',
    'dealer_inventory_booking_allocation',
    'dealer_inventory_transaction',
    'dealer_inventory_lot',
    'dealer_procurement_application_channel_allocation',
    'dealer_procurement_confirmation_placeholder',
    'dealer_procurement_application',
    'dealer_procurement_rule',
    'dealer_itinerary_inventory',
    'dealer_relationship',
    'customer_payment_link',
    'customer_payment',
    'cruise_remittance',
    'order_confirmation',
    'booking_cost_item',
    'booking_guest',
    'booking_extra_fee',
    'booking_cabin',
    'booking_application',
    'add_cabin_cost_revision',
    'add_cabin_item',
    'add_cabin_batch',
    'itinerary_cabin_allocation',
    'cruise_itinerary',
    'cruise_route_node',
    'cruise_route',
    'cruise_cabin',
    'cruise_dining',
    'cruise_entertainment',
    'cruise_service',
    'supplier',
    'cruise'
  ];
  existing_tables text[];
BEGIN
  SELECT array_agg(format('%I', table_name) ORDER BY array_position(target_tables, table_name))
  INTO existing_tables
  FROM unnest(target_tables) AS table_name
  WHERE to_regclass(format('public.%I', table_name)) IS NOT NULL;

  IF existing_tables IS NOT NULL AND array_length(existing_tables, 1) > 0 THEN
    EXECUTE 'TRUNCATE TABLE ' || array_to_string(existing_tables, ', ') || ' RESTART IDENTITY';
  END IF;
END $$;

DELETE FROM company;

DROP TABLE IF EXISTS dealer_procurement_application_channel_allocation;
DROP TABLE IF EXISTS dealer_inventory_booking_allocation CASCADE;
DROP TABLE IF EXISTS dealer_inventory_transaction CASCADE;
DROP TABLE IF EXISTS dealer_inventory_lot CASCADE;
DROP TABLE IF EXISTS dealer_itinerary_inventory CASCADE;
DROP TABLE IF EXISTS itinerary_cabin_allocation CASCADE;
DROP TABLE IF EXISTS booking_cabin CASCADE;
DROP TABLE IF EXISTS add_cabin_item CASCADE;
DROP TABLE IF EXISTS workspace_inventory_txn CASCADE;
DROP TABLE IF EXISTS workspace_inventory_lot CASCADE;
DROP TABLE IF EXISTS workspace_inventory_pool CASCADE;

ALTER TABLE IF EXISTS workspace_procurement_request
  DROP COLUMN IF EXISTS channel_allocations;
ALTER TABLE IF EXISTS workspace_procurement_inbox
  DROP COLUMN IF EXISTS channel_allocations;
ALTER TABLE IF EXISTS workspace_procurement_receipt
  DROP COLUMN IF EXISTS channel_allocations;

CREATE TABLE IF NOT EXISTS booking_cabin (
  id BIGSERIAL PRIMARY KEY,
  booking_application_id BIGINT NOT NULL REFERENCES booking_application(id) ON DELETE CASCADE,
  cabin_id BIGINT NOT NULL REFERENCES cruise_cabin(id) ON DELETE CASCADE,
  quantity INTEGER NOT NULL DEFAULT 0,
  unit_price NUMERIC(14, 2) NOT NULL DEFAULT 0,
  is_assigned BOOLEAN NOT NULL DEFAULT FALSE,
  remark TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CHECK (quantity >= 0),
  CHECK (unit_price >= 0)
);

CREATE INDEX IF NOT EXISTS idx_booking_cabin_booking_id
  ON booking_cabin(booking_application_id);

CREATE INDEX IF NOT EXISTS idx_booking_cabin_cabin_id
  ON booking_cabin(cabin_id);

CREATE TABLE IF NOT EXISTS itinerary_cabin_allocation (
  id BIGSERIAL PRIMARY KEY,
  itinerary_id BIGINT NOT NULL REFERENCES cruise_itinerary(id) ON DELETE CASCADE,
  cabin_id BIGINT NOT NULL REFERENCES cruise_cabin(id) ON DELETE CASCADE,
  quantity INTEGER NOT NULL DEFAULT 0,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE (itinerary_id, cabin_id),
  CHECK (quantity >= 0)
);

CREATE INDEX IF NOT EXISTS idx_itinerary_cabin_allocation_itinerary_id
  ON itinerary_cabin_allocation(itinerary_id);

CREATE TABLE IF NOT EXISTS add_cabin_item (
  id BIGSERIAL PRIMARY KEY,
  batch_id BIGINT NOT NULL REFERENCES add_cabin_batch(id) ON DELETE CASCADE,
  cabin_id BIGINT NOT NULL REFERENCES cruise_cabin(id) ON DELETE CASCADE,
  quantity INTEGER NOT NULL DEFAULT 0,
  unit_price NUMERIC(14, 2) NOT NULL DEFAULT 0,
  CHECK (quantity >= 0),
  CHECK (unit_price >= 0)
);

CREATE INDEX IF NOT EXISTS idx_add_cabin_item_batch_id
  ON add_cabin_item(batch_id);

CREATE TABLE IF NOT EXISTS dealer_itinerary_inventory (
  id BIGSERIAL PRIMARY KEY,
  dealer_organization_id BIGINT NOT NULL REFERENCES dealer_organization(id) ON DELETE CASCADE,
  itinerary_id BIGINT NOT NULL REFERENCES cruise_itinerary(id) ON DELETE CASCADE,
  cabin_id BIGINT NOT NULL REFERENCES cruise_cabin(id) ON DELETE CASCADE,
  quantity INTEGER NOT NULL DEFAULT 0,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE (dealer_organization_id, itinerary_id, cabin_id),
  CHECK (quantity >= 0)
);

CREATE INDEX IF NOT EXISTS idx_dealer_itinerary_inventory_org
  ON dealer_itinerary_inventory(dealer_organization_id);
CREATE INDEX IF NOT EXISTS idx_dealer_itinerary_inventory_itinerary
  ON dealer_itinerary_inventory(itinerary_id);
CREATE INDEX IF NOT EXISTS idx_dealer_itinerary_inventory_org_itinerary
  ON dealer_itinerary_inventory(dealer_organization_id, itinerary_id);

CREATE TABLE IF NOT EXISTS dealer_inventory_lot (
  id BIGSERIAL PRIMARY KEY,
  dealer_organization_id BIGINT NOT NULL REFERENCES dealer_organization(id) ON DELETE CASCADE,
  source_primary_dealer_id BIGINT NOT NULL REFERENCES dealer_organization(id) ON DELETE CASCADE,
  procurement_application_id BIGINT NOT NULL REFERENCES dealer_procurement_application(id) ON DELETE CASCADE,
  itinerary_id BIGINT NOT NULL REFERENCES cruise_itinerary(id) ON DELETE CASCADE,
  cabin_id BIGINT NOT NULL REFERENCES cruise_cabin(id) ON DELETE CASCADE,
  quantity INTEGER NOT NULL,
  remaining_quantity INTEGER NOT NULL,
  unit_price NUMERIC(14, 2) NOT NULL DEFAULT 0,
  acquired_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  created_by_user_id BIGINT REFERENCES user_account(id) ON DELETE SET NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CHECK (quantity > 0),
  CHECK (remaining_quantity >= 0),
  CHECK (remaining_quantity <= quantity),
  CHECK (unit_price >= 0)
);

CREATE INDEX IF NOT EXISTS idx_dealer_inventory_lot_org
  ON dealer_inventory_lot(dealer_organization_id, acquired_at DESC);
CREATE INDEX IF NOT EXISTS idx_dealer_inventory_lot_primary_source
  ON dealer_inventory_lot(source_primary_dealer_id, dealer_organization_id);
CREATE INDEX IF NOT EXISTS idx_dealer_inventory_lot_procurement_application
  ON dealer_inventory_lot(procurement_application_id);

CREATE TABLE IF NOT EXISTS dealer_inventory_transaction (
  id BIGSERIAL PRIMARY KEY,
  dealer_organization_id BIGINT NOT NULL REFERENCES dealer_organization(id) ON DELETE CASCADE,
  counterparty_dealer_organization_id BIGINT REFERENCES dealer_organization(id) ON DELETE SET NULL,
  procurement_application_id BIGINT NOT NULL REFERENCES dealer_procurement_application(id) ON DELETE CASCADE,
  itinerary_id BIGINT NOT NULL REFERENCES cruise_itinerary(id) ON DELETE CASCADE,
  cabin_id BIGINT NOT NULL REFERENCES cruise_cabin(id) ON DELETE CASCADE,
  transaction_type VARCHAR(30) NOT NULL,
  quantity INTEGER NOT NULL,
  unit_price NUMERIC(14, 2) NOT NULL DEFAULT 0,
  created_by_user_id BIGINT REFERENCES user_account(id) ON DELETE SET NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CHECK (transaction_type IN ('primary_transfer_out', 'secondary_transfer_in')),
  CHECK (quantity > 0),
  CHECK (unit_price >= 0)
);

CREATE INDEX IF NOT EXISTS idx_dealer_inventory_transaction_org
  ON dealer_inventory_transaction(dealer_organization_id, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_dealer_inventory_transaction_procurement_application
  ON dealer_inventory_transaction(procurement_application_id);
CREATE INDEX IF NOT EXISTS idx_dealer_inventory_transaction_itinerary_cabin
  ON dealer_inventory_transaction(itinerary_id, cabin_id);

CREATE TABLE IF NOT EXISTS dealer_inventory_booking_allocation (
  id BIGSERIAL PRIMARY KEY,
  booking_application_id BIGINT NOT NULL REFERENCES booking_application(id) ON DELETE CASCADE,
  booking_cabin_id BIGINT REFERENCES booking_cabin(id) ON DELETE CASCADE,
  dealer_inventory_lot_id BIGINT NOT NULL REFERENCES dealer_inventory_lot(id) ON DELETE CASCADE,
  quantity INTEGER NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CHECK (quantity > 0)
);

CREATE INDEX IF NOT EXISTS idx_dealer_inventory_booking_allocation_booking
  ON dealer_inventory_booking_allocation(booking_application_id);
CREATE INDEX IF NOT EXISTS idx_dealer_inventory_booking_allocation_lot
  ON dealer_inventory_booking_allocation(dealer_inventory_lot_id);
CREATE INDEX IF NOT EXISTS idx_dealer_inventory_booking_allocation_booking_cabin
  ON dealer_inventory_booking_allocation(booking_cabin_id);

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

INSERT INTO workspace (
  workspace_code,
  workspace_name,
  workspace_type,
  status
)
VALUES (
  'platform-template',
  '平台模板空间',
  'platform_template',
  'active'
)
ON CONFLICT (workspace_code)
DO UPDATE SET
  workspace_name = EXCLUDED.workspace_name,
  workspace_type = EXCLUDED.workspace_type,
  status = EXCLUDED.status,
  updated_at = NOW();

INSERT INTO workspace (
  workspace_code,
  workspace_name,
  workspace_type,
  owner_primary_dealer_id,
  status
)
SELECT
  'primary-' || d.id::text,
  d.name || ' · 一级经营空间',
  'primary_runtime',
  d.id,
  CASE WHEN d.status = 'active' THEN 'active' ELSE 'disabled' END
FROM dealer_organization d
WHERE d.dealer_type = 'primary'
ON CONFLICT (workspace_code)
DO UPDATE SET
  workspace_name = EXCLUDED.workspace_name,
  workspace_type = EXCLUDED.workspace_type,
  owner_primary_dealer_id = EXCLUDED.owner_primary_dealer_id,
  status = EXCLUDED.status,
  updated_at = NOW();

INSERT INTO user_workspace_membership (
  user_id,
  workspace_id,
  role_in_workspace,
  is_default
)
SELECT
  u.id,
  w.id,
  CASE WHEN w.workspace_type = 'platform_template' THEN 'admin' ELSE 'observer' END,
  w.workspace_type = 'platform_template'
FROM user_account u
INNER JOIN workspace w ON w.status = 'active'
WHERE u.status = 'active'
  AND u.system_role = 'admin'
ON CONFLICT (user_id, workspace_id)
DO UPDATE SET
  role_in_workspace = EXCLUDED.role_in_workspace,
  is_default = user_workspace_membership.is_default OR EXCLUDED.is_default,
  updated_at = NOW();

INSERT INTO user_workspace_membership (
  user_id,
  workspace_id,
  role_in_workspace,
  is_default
)
SELECT
  u.id,
  w.id,
  'owner',
  TRUE
FROM user_account u
INNER JOIN workspace w
  ON w.workspace_type = 'primary_runtime'
 AND w.owner_primary_dealer_id = u.dealer_organization_id
WHERE u.status = 'active'
  AND u.system_role <> 'admin'
  AND u.dealer_user_type = 'primary'
  AND u.dealer_organization_id IS NOT NULL
ON CONFLICT (user_id, workspace_id)
DO UPDATE SET
  role_in_workspace = EXCLUDED.role_in_workspace,
  is_default = TRUE,
  updated_at = NOW();
