CREATE TABLE IF NOT EXISTS dealer_public_offer_pool (
  id BIGSERIAL PRIMARY KEY,
  primary_dealer_id BIGINT NOT NULL REFERENCES dealer_organization(id) ON DELETE CASCADE,
  itinerary_id BIGINT NOT NULL REFERENCES cruise_itinerary(id) ON DELETE CASCADE,
  status VARCHAR(20) NOT NULL DEFAULT 'active',
  note TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE (primary_dealer_id, itinerary_id),
  CHECK (status IN ('active', 'disabled'))
);

CREATE INDEX IF NOT EXISTS idx_dealer_public_offer_pool_primary_status
  ON dealer_public_offer_pool(primary_dealer_id, status, updated_at DESC);

CREATE INDEX IF NOT EXISTS idx_dealer_public_offer_pool_itinerary
  ON dealer_public_offer_pool(itinerary_id, updated_at DESC);

CREATE TABLE IF NOT EXISTS dealer_public_offer_pool_member (
  id BIGSERIAL PRIMARY KEY,
  pool_id BIGINT NOT NULL REFERENCES dealer_public_offer_pool(id) ON DELETE CASCADE,
  secondary_dealer_id BIGINT NOT NULL REFERENCES dealer_organization(id) ON DELETE CASCADE,
  status VARCHAR(20) NOT NULL DEFAULT 'active',
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE (pool_id, secondary_dealer_id),
  CHECK (status IN ('active', 'disabled'))
);

CREATE INDEX IF NOT EXISTS idx_dealer_public_offer_pool_member_pool
  ON dealer_public_offer_pool_member(pool_id, status, updated_at DESC);

CREATE INDEX IF NOT EXISTS idx_dealer_public_offer_pool_member_secondary
  ON dealer_public_offer_pool_member(secondary_dealer_id, status, updated_at DESC);

CREATE TABLE IF NOT EXISTS dealer_public_offer_pool_cabin (
  id BIGSERIAL PRIMARY KEY,
  pool_id BIGINT NOT NULL REFERENCES dealer_public_offer_pool(id) ON DELETE CASCADE,
  cabin_id BIGINT NOT NULL REFERENCES cruise_cabin(id) ON DELETE CASCADE,
  offer_enabled BOOLEAN NOT NULL DEFAULT FALSE,
  offer_quantity INTEGER NOT NULL DEFAULT 0,
  offer_price NUMERIC(12, 2),
  allow_discount_request BOOLEAN NOT NULL DEFAULT FALSE,
  discount_reason_required BOOLEAN NOT NULL DEFAULT FALSE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE (pool_id, cabin_id),
  CHECK (offer_quantity >= 0),
  CHECK (offer_price IS NULL OR offer_price >= 0),
  CHECK (NOT discount_reason_required OR allow_discount_request)
);

CREATE INDEX IF NOT EXISTS idx_dealer_public_offer_pool_cabin_pool
  ON dealer_public_offer_pool_cabin(pool_id, updated_at DESC);

CREATE INDEX IF NOT EXISTS idx_dealer_public_offer_pool_cabin_cabin
  ON dealer_public_offer_pool_cabin(cabin_id, updated_at DESC);

CREATE TABLE IF NOT EXISTS dealer_public_offer_pool_cabin_log (
  id BIGSERIAL PRIMARY KEY,
  pool_id BIGINT NOT NULL REFERENCES dealer_public_offer_pool(id) ON DELETE CASCADE,
  cabin_id BIGINT NOT NULL REFERENCES cruise_cabin(id) ON DELETE CASCADE,
  operator_user_id BIGINT REFERENCES user_account(id) ON DELETE SET NULL,
  before_offer_enabled BOOLEAN NOT NULL DEFAULT FALSE,
  after_offer_enabled BOOLEAN NOT NULL DEFAULT FALSE,
  before_offer_quantity INTEGER NOT NULL DEFAULT 0,
  after_offer_quantity INTEGER NOT NULL DEFAULT 0,
  before_offer_price NUMERIC(12, 2),
  after_offer_price NUMERIC(12, 2),
  before_allow_discount_request BOOLEAN NOT NULL DEFAULT FALSE,
  after_allow_discount_request BOOLEAN NOT NULL DEFAULT FALSE,
  before_discount_reason_required BOOLEAN NOT NULL DEFAULT FALSE,
  after_discount_reason_required BOOLEAN NOT NULL DEFAULT FALSE,
  reason TEXT NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CHECK (before_offer_quantity >= 0),
  CHECK (after_offer_quantity >= 0),
  CHECK (before_offer_price IS NULL OR before_offer_price >= 0),
  CHECK (after_offer_price IS NULL OR after_offer_price >= 0),
  CHECK (NOT before_discount_reason_required OR before_allow_discount_request),
  CHECK (NOT after_discount_reason_required OR after_allow_discount_request)
);

CREATE INDEX IF NOT EXISTS idx_dealer_public_offer_pool_cabin_log_scope
  ON dealer_public_offer_pool_cabin_log(pool_id, cabin_id, created_at DESC);

CREATE TABLE IF NOT EXISTS dealer_public_offer_pool_member_log (
  id BIGSERIAL PRIMARY KEY,
  pool_id BIGINT NOT NULL REFERENCES dealer_public_offer_pool(id) ON DELETE CASCADE,
  secondary_dealer_id BIGINT NOT NULL REFERENCES dealer_organization(id) ON DELETE CASCADE,
  operator_user_id BIGINT REFERENCES user_account(id) ON DELETE SET NULL,
  before_status VARCHAR(20) NOT NULL DEFAULT 'disabled',
  after_status VARCHAR(20) NOT NULL DEFAULT 'active',
  reason TEXT NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CHECK (before_status IN ('active', 'disabled')),
  CHECK (after_status IN ('active', 'disabled'))
);

CREATE INDEX IF NOT EXISTS idx_dealer_public_offer_pool_member_log_scope
  ON dealer_public_offer_pool_member_log(pool_id, secondary_dealer_id, created_at DESC);

ALTER TABLE dealer_quota_request
  ADD COLUMN IF NOT EXISTS offer_pool_type VARCHAR(20) NOT NULL DEFAULT 'exclusive',
  ADD COLUMN IF NOT EXISTS public_offer_pool_id BIGINT REFERENCES dealer_public_offer_pool(id) ON DELETE SET NULL;

ALTER TABLE dealer_quota_request
  DROP CONSTRAINT IF EXISTS dealer_quota_request_offer_pool_type_check;

ALTER TABLE dealer_quota_request
  ADD CONSTRAINT dealer_quota_request_offer_pool_type_check
  CHECK (offer_pool_type IN ('exclusive', 'public'));

CREATE INDEX IF NOT EXISTS idx_dealer_quota_request_offer_pool
  ON dealer_quota_request(offer_pool_type, public_offer_pool_id, submitted_at DESC);

ALTER TABLE dealer_procurement_application
  ADD COLUMN IF NOT EXISTS offer_pool_type VARCHAR(20) NOT NULL DEFAULT 'exclusive',
  ADD COLUMN IF NOT EXISTS public_offer_pool_id BIGINT REFERENCES dealer_public_offer_pool(id) ON DELETE SET NULL,
  ADD COLUMN IF NOT EXISTS public_offer_pool_cabin_id BIGINT REFERENCES dealer_public_offer_pool_cabin(id) ON DELETE SET NULL,
  ADD COLUMN IF NOT EXISTS secondary_offer_plan_id BIGINT REFERENCES secondary_offer_plan(id) ON DELETE SET NULL;

ALTER TABLE dealer_procurement_application
  DROP CONSTRAINT IF EXISTS dealer_procurement_application_offer_pool_type_check;

ALTER TABLE dealer_procurement_application
  ADD CONSTRAINT dealer_procurement_application_offer_pool_type_check
  CHECK (offer_pool_type IN ('exclusive', 'public'));

CREATE INDEX IF NOT EXISTS idx_dealer_procurement_application_offer_pool
  ON dealer_procurement_application(offer_pool_type, public_offer_pool_id, submitted_at DESC);

CREATE INDEX IF NOT EXISTS idx_dealer_procurement_application_public_pool_cabin
  ON dealer_procurement_application(public_offer_pool_cabin_id);

CREATE INDEX IF NOT EXISTS idx_dealer_procurement_application_secondary_offer_plan
  ON dealer_procurement_application(secondary_offer_plan_id);

UPDATE dealer_procurement_application a
SET secondary_offer_plan_id = sop.id
FROM secondary_offer_plan sop
WHERE a.secondary_offer_plan_id IS NULL
  AND a.offer_pool_type = 'exclusive'
  AND sop.primary_dealer_id = a.primary_dealer_id
  AND sop.secondary_dealer_id = a.secondary_dealer_id
  AND sop.itinerary_id = a.itinerary_id
  AND sop.cabin_id = a.cabin_id;

UPDATE dealer_quota_request qr
SET
  offer_pool_type = scope.offer_pool_type,
  public_offer_pool_id = scope.public_offer_pool_id
FROM (
  SELECT
    quota_request_id,
    MIN(offer_pool_type) AS offer_pool_type,
    MIN(public_offer_pool_id) AS public_offer_pool_id
  FROM dealer_procurement_application
  WHERE quota_request_id IS NOT NULL
  GROUP BY quota_request_id
) scope
WHERE qr.id = scope.quota_request_id
  AND (
    qr.offer_pool_type IS DISTINCT FROM scope.offer_pool_type
    OR qr.public_offer_pool_id IS DISTINCT FROM scope.public_offer_pool_id
  );

ALTER TABLE IF EXISTS workspace_procurement_request
  ADD COLUMN IF NOT EXISTS offer_pool_type VARCHAR(20) NOT NULL DEFAULT 'exclusive',
  ADD COLUMN IF NOT EXISTS public_offer_pool_id BIGINT REFERENCES dealer_public_offer_pool(id) ON DELETE SET NULL,
  ADD COLUMN IF NOT EXISTS public_offer_pool_cabin_id BIGINT REFERENCES dealer_public_offer_pool_cabin(id) ON DELETE SET NULL,
  ADD COLUMN IF NOT EXISTS secondary_offer_plan_id BIGINT REFERENCES secondary_offer_plan(id) ON DELETE SET NULL;

ALTER TABLE IF EXISTS workspace_procurement_request
  DROP CONSTRAINT IF EXISTS workspace_procurement_request_offer_pool_type_check;

ALTER TABLE IF EXISTS workspace_procurement_request
  ADD CONSTRAINT workspace_procurement_request_offer_pool_type_check
  CHECK (offer_pool_type IN ('exclusive', 'public'));

ALTER TABLE IF EXISTS workspace_procurement_inbox
  ADD COLUMN IF NOT EXISTS offer_pool_type VARCHAR(20) NOT NULL DEFAULT 'exclusive',
  ADD COLUMN IF NOT EXISTS public_offer_pool_id BIGINT REFERENCES dealer_public_offer_pool(id) ON DELETE SET NULL,
  ADD COLUMN IF NOT EXISTS public_offer_pool_cabin_id BIGINT REFERENCES dealer_public_offer_pool_cabin(id) ON DELETE SET NULL,
  ADD COLUMN IF NOT EXISTS secondary_offer_plan_id BIGINT REFERENCES secondary_offer_plan(id) ON DELETE SET NULL;

ALTER TABLE IF EXISTS workspace_procurement_inbox
  DROP CONSTRAINT IF EXISTS workspace_procurement_inbox_offer_pool_type_check;

ALTER TABLE IF EXISTS workspace_procurement_inbox
  ADD CONSTRAINT workspace_procurement_inbox_offer_pool_type_check
  CHECK (offer_pool_type IN ('exclusive', 'public'));

ALTER TABLE IF EXISTS workspace_procurement_receipt
  ADD COLUMN IF NOT EXISTS offer_pool_type VARCHAR(20) NOT NULL DEFAULT 'exclusive',
  ADD COLUMN IF NOT EXISTS public_offer_pool_id BIGINT REFERENCES dealer_public_offer_pool(id) ON DELETE SET NULL,
  ADD COLUMN IF NOT EXISTS public_offer_pool_cabin_id BIGINT REFERENCES dealer_public_offer_pool_cabin(id) ON DELETE SET NULL,
  ADD COLUMN IF NOT EXISTS secondary_offer_plan_id BIGINT REFERENCES secondary_offer_plan(id) ON DELETE SET NULL;

ALTER TABLE IF EXISTS workspace_procurement_receipt
  DROP CONSTRAINT IF EXISTS workspace_procurement_receipt_offer_pool_type_check;

ALTER TABLE IF EXISTS workspace_procurement_receipt
  ADD CONSTRAINT workspace_procurement_receipt_offer_pool_type_check
  CHECK (offer_pool_type IN ('exclusive', 'public'));

CREATE INDEX IF NOT EXISTS idx_workspace_procurement_request_offer_pool
  ON workspace_procurement_request(workspace_id, offer_pool_type, public_offer_pool_id);

CREATE INDEX IF NOT EXISTS idx_workspace_procurement_inbox_offer_pool
  ON workspace_procurement_inbox(workspace_id, offer_pool_type, public_offer_pool_id);

CREATE INDEX IF NOT EXISTS idx_workspace_procurement_receipt_offer_pool
  ON workspace_procurement_receipt(workspace_id, offer_pool_type, public_offer_pool_id);

UPDATE workspace_procurement_request r
SET
  offer_pool_type = a.offer_pool_type,
  public_offer_pool_id = a.public_offer_pool_id,
  public_offer_pool_cabin_id = a.public_offer_pool_cabin_id,
  secondary_offer_plan_id = a.secondary_offer_plan_id
FROM dealer_procurement_application a
WHERE r.legacy_application_id = a.id
  AND (
    r.offer_pool_type IS DISTINCT FROM a.offer_pool_type
    OR r.public_offer_pool_id IS DISTINCT FROM a.public_offer_pool_id
    OR r.public_offer_pool_cabin_id IS DISTINCT FROM a.public_offer_pool_cabin_id
    OR r.secondary_offer_plan_id IS DISTINCT FROM a.secondary_offer_plan_id
  );

UPDATE workspace_procurement_inbox i
SET
  offer_pool_type = a.offer_pool_type,
  public_offer_pool_id = a.public_offer_pool_id,
  public_offer_pool_cabin_id = a.public_offer_pool_cabin_id,
  secondary_offer_plan_id = a.secondary_offer_plan_id
FROM dealer_procurement_application a
WHERE i.legacy_application_id = a.id
  AND (
    i.offer_pool_type IS DISTINCT FROM a.offer_pool_type
    OR i.public_offer_pool_id IS DISTINCT FROM a.public_offer_pool_id
    OR i.public_offer_pool_cabin_id IS DISTINCT FROM a.public_offer_pool_cabin_id
    OR i.secondary_offer_plan_id IS DISTINCT FROM a.secondary_offer_plan_id
  );

UPDATE workspace_procurement_receipt r
SET
  offer_pool_type = a.offer_pool_type,
  public_offer_pool_id = a.public_offer_pool_id,
  public_offer_pool_cabin_id = a.public_offer_pool_cabin_id,
  secondary_offer_plan_id = a.secondary_offer_plan_id
FROM dealer_procurement_application a
WHERE r.legacy_application_id = a.id
  AND (
    r.offer_pool_type IS DISTINCT FROM a.offer_pool_type
    OR r.public_offer_pool_id IS DISTINCT FROM a.public_offer_pool_id
    OR r.public_offer_pool_cabin_id IS DISTINCT FROM a.public_offer_pool_cabin_id
    OR r.secondary_offer_plan_id IS DISTINCT FROM a.secondary_offer_plan_id
  );
