CREATE TABLE IF NOT EXISTS dealer_secondary_payment (
  id BIGSERIAL PRIMARY KEY,
  primary_dealer_id BIGINT NOT NULL REFERENCES dealer_organization(id) ON DELETE RESTRICT,
  secondary_dealer_id BIGINT NOT NULL REFERENCES dealer_organization(id) ON DELETE RESTRICT,
  itinerary_id BIGINT NOT NULL REFERENCES cruise_itinerary(id) ON DELETE RESTRICT,
  payment_date DATE NOT NULL,
  amount NUMERIC(14, 2) NOT NULL DEFAULT 0,
  project VARCHAR(80) NOT NULL,
  attachments TEXT[] NOT NULL DEFAULT ARRAY[]::text[],
  remark TEXT,
  created_by_user_id BIGINT REFERENCES user_account(id) ON DELETE SET NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CHECK (amount >= 0)
);

CREATE INDEX IF NOT EXISTS idx_dealer_secondary_payment_primary_itinerary
  ON dealer_secondary_payment(primary_dealer_id, itinerary_id, payment_date DESC, id DESC);

CREATE INDEX IF NOT EXISTS idx_dealer_secondary_payment_secondary_itinerary
  ON dealer_secondary_payment(secondary_dealer_id, itinerary_id, payment_date DESC, id DESC);

CREATE TABLE IF NOT EXISTS dealer_secondary_payment_link (
  id BIGSERIAL PRIMARY KEY,
  payment_id BIGINT NOT NULL REFERENCES dealer_secondary_payment(id) ON DELETE CASCADE,
  quota_request_id BIGINT NOT NULL REFERENCES dealer_quota_request(id) ON DELETE RESTRICT,
  amount NUMERIC(14, 2) NOT NULL DEFAULT 0,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE (payment_id, quota_request_id),
  CHECK (amount > 0)
);

CREATE INDEX IF NOT EXISTS idx_dealer_secondary_payment_link_payment
  ON dealer_secondary_payment_link(payment_id);

CREATE INDEX IF NOT EXISTS idx_dealer_secondary_payment_link_request
  ON dealer_secondary_payment_link(quota_request_id);

CREATE TABLE IF NOT EXISTS workspace_secondary_payment (
  id BIGSERIAL PRIMARY KEY,
  workspace_id BIGINT NOT NULL REFERENCES workspace(id) ON DELETE CASCADE,
  legacy_payment_id BIGINT REFERENCES dealer_secondary_payment(id) ON DELETE SET NULL,
  primary_dealer_id BIGINT NOT NULL REFERENCES dealer_organization(id) ON DELETE RESTRICT,
  secondary_dealer_id BIGINT NOT NULL REFERENCES dealer_organization(id) ON DELETE RESTRICT,
  itinerary_id BIGINT NOT NULL REFERENCES cruise_itinerary(id) ON DELETE RESTRICT,
  payment_date DATE NOT NULL,
  amount NUMERIC(14, 2) NOT NULL DEFAULT 0,
  project VARCHAR(80) NOT NULL,
  attachments TEXT[] NOT NULL DEFAULT ARRAY[]::text[],
  remark TEXT,
  created_by_user_id BIGINT REFERENCES user_account(id) ON DELETE SET NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE (workspace_id, legacy_payment_id),
  CHECK (amount >= 0)
);

CREATE INDEX IF NOT EXISTS idx_workspace_secondary_payment_workspace
  ON workspace_secondary_payment(workspace_id, itinerary_id, payment_date DESC, id DESC);

CREATE INDEX IF NOT EXISTS idx_workspace_secondary_payment_secondary
  ON workspace_secondary_payment(workspace_id, secondary_dealer_id, itinerary_id, payment_date DESC, id DESC);

CREATE TABLE IF NOT EXISTS workspace_secondary_payment_link (
  id BIGSERIAL PRIMARY KEY,
  workspace_id BIGINT NOT NULL REFERENCES workspace(id) ON DELETE CASCADE,
  payment_id BIGINT NOT NULL REFERENCES workspace_secondary_payment(id) ON DELETE CASCADE,
  legacy_payment_id BIGINT REFERENCES dealer_secondary_payment(id) ON DELETE SET NULL,
  quota_request_id BIGINT NOT NULL REFERENCES dealer_quota_request(id) ON DELETE RESTRICT,
  amount NUMERIC(14, 2) NOT NULL DEFAULT 0,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE (payment_id, quota_request_id),
  UNIQUE (workspace_id, legacy_payment_id, quota_request_id),
  CHECK (amount > 0)
);

CREATE INDEX IF NOT EXISTS idx_workspace_secondary_payment_link_workspace
  ON workspace_secondary_payment_link(workspace_id, quota_request_id, payment_id);

CREATE INDEX IF NOT EXISTS idx_workspace_secondary_payment_link_payment
  ON workspace_secondary_payment_link(payment_id);
