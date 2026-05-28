CREATE TABLE IF NOT EXISTS dealer_inventory_transaction (
  id BIGSERIAL PRIMARY KEY,
  dealer_organization_id BIGINT NOT NULL REFERENCES dealer_organization(id) ON DELETE CASCADE,
  counterparty_dealer_organization_id BIGINT REFERENCES dealer_organization(id) ON DELETE SET NULL,
  procurement_application_id BIGINT NOT NULL REFERENCES dealer_procurement_application(id) ON DELETE CASCADE,
  itinerary_id BIGINT NOT NULL REFERENCES cruise_itinerary(id) ON DELETE CASCADE,
  cabin_id BIGINT NOT NULL REFERENCES cruise_cabin(id) ON DELETE CASCADE,
  channel_type VARCHAR(20) NOT NULL,
  transaction_type VARCHAR(30) NOT NULL,
  quantity INTEGER NOT NULL,
  unit_price NUMERIC(14, 2) NOT NULL DEFAULT 0,
  created_by_user_id BIGINT REFERENCES user_account(id) ON DELETE SET NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CHECK (channel_type IN ('bl', 'buyout', 'fit')),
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

CREATE TABLE IF NOT EXISTS dealer_inventory_lot (
  id BIGSERIAL PRIMARY KEY,
  dealer_organization_id BIGINT NOT NULL REFERENCES dealer_organization(id) ON DELETE CASCADE,
  source_primary_dealer_id BIGINT NOT NULL REFERENCES dealer_organization(id) ON DELETE CASCADE,
  procurement_application_id BIGINT NOT NULL REFERENCES dealer_procurement_application(id) ON DELETE CASCADE,
  itinerary_id BIGINT NOT NULL REFERENCES cruise_itinerary(id) ON DELETE CASCADE,
  cabin_id BIGINT NOT NULL REFERENCES cruise_cabin(id) ON DELETE CASCADE,
  channel_type VARCHAR(20) NOT NULL,
  quantity INTEGER NOT NULL,
  remaining_quantity INTEGER NOT NULL,
  unit_price NUMERIC(14, 2) NOT NULL DEFAULT 0,
  acquired_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  created_by_user_id BIGINT REFERENCES user_account(id) ON DELETE SET NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CHECK (channel_type IN ('bl', 'buyout', 'fit')),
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
