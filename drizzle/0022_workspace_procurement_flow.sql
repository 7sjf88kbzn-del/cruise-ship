CREATE TABLE IF NOT EXISTS workspace_procurement_request (
  id BIGSERIAL PRIMARY KEY,
  workspace_id BIGINT NOT NULL REFERENCES workspace(id) ON DELETE CASCADE,
  counterparty_workspace_id BIGINT REFERENCES workspace(id) ON DELETE SET NULL,
  legacy_application_id BIGINT UNIQUE REFERENCES dealer_procurement_application(id) ON DELETE SET NULL,
  application_no VARCHAR(60) NOT NULL,
  source_legacy_application_id BIGINT REFERENCES dealer_procurement_application(id) ON DELETE SET NULL,
  primary_dealer_id BIGINT NOT NULL REFERENCES dealer_organization(id) ON DELETE RESTRICT,
  primary_dealer_name VARCHAR(120) NOT NULL,
  primary_dealer_code VARCHAR(40) NOT NULL,
  secondary_dealer_id BIGINT NOT NULL REFERENCES dealer_organization(id) ON DELETE RESTRICT,
  secondary_dealer_name VARCHAR(120) NOT NULL,
  secondary_dealer_code VARCHAR(40) NOT NULL,
  itinerary_id BIGINT NOT NULL REFERENCES cruise_itinerary(id) ON DELETE RESTRICT,
  itinerary_name VARCHAR(160) NOT NULL,
  cruise_id BIGINT NOT NULL REFERENCES cruise(id) ON DELETE RESTRICT,
  cruise_name VARCHAR(120) NOT NULL,
  cabin_id BIGINT NOT NULL REFERENCES cruise_cabin(id) ON DELETE RESTRICT,
  cabin_name VARCHAR(120) NOT NULL,
  cabin_short_code VARCHAR(40),
  quantity INTEGER NOT NULL,
  purchase_mode VARCHAR(20) NOT NULL,
  base_price NUMERIC(14, 2) NOT NULL DEFAULT 0,
  requested_price NUMERIC(14, 2) NOT NULL DEFAULT 0,
  discount_reason TEXT,
  status VARCHAR(20) NOT NULL,
  review_comment TEXT,
  reviewed_at TIMESTAMPTZ,
  reviewed_by_user_id BIGINT REFERENCES user_account(id) ON DELETE SET NULL,
  created_by_user_id BIGINT REFERENCES user_account(id) ON DELETE SET NULL,
  submitted_at TIMESTAMPTZ NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE (workspace_id, application_no),
  CHECK (purchase_mode IN ('base', 'discount')),
  CHECK (status IN ('pending', 'approved', 'rejected', 'transferred')),
  CHECK (quantity > 0),
  CHECK (base_price >= 0),
  CHECK (requested_price >= 0)
);

CREATE INDEX IF NOT EXISTS idx_workspace_procurement_request_workspace
  ON workspace_procurement_request(workspace_id, status, submitted_at DESC);

CREATE INDEX IF NOT EXISTS idx_workspace_procurement_request_counterparty
  ON workspace_procurement_request(counterparty_workspace_id, submitted_at DESC);

CREATE TABLE IF NOT EXISTS workspace_procurement_inbox (
  id BIGSERIAL PRIMARY KEY,
  workspace_id BIGINT NOT NULL REFERENCES workspace(id) ON DELETE CASCADE,
  counterparty_workspace_id BIGINT REFERENCES workspace(id) ON DELETE SET NULL,
  request_workspace_id BIGINT REFERENCES workspace(id) ON DELETE SET NULL,
  source_request_id BIGINT REFERENCES workspace_procurement_request(id) ON DELETE SET NULL,
  legacy_application_id BIGINT UNIQUE REFERENCES dealer_procurement_application(id) ON DELETE SET NULL,
  application_no VARCHAR(60) NOT NULL,
  source_legacy_application_id BIGINT REFERENCES dealer_procurement_application(id) ON DELETE SET NULL,
  primary_dealer_id BIGINT NOT NULL REFERENCES dealer_organization(id) ON DELETE RESTRICT,
  primary_dealer_name VARCHAR(120) NOT NULL,
  primary_dealer_code VARCHAR(40) NOT NULL,
  secondary_dealer_id BIGINT NOT NULL REFERENCES dealer_organization(id) ON DELETE RESTRICT,
  secondary_dealer_name VARCHAR(120) NOT NULL,
  secondary_dealer_code VARCHAR(40) NOT NULL,
  itinerary_id BIGINT NOT NULL REFERENCES cruise_itinerary(id) ON DELETE RESTRICT,
  itinerary_name VARCHAR(160) NOT NULL,
  cruise_id BIGINT NOT NULL REFERENCES cruise(id) ON DELETE RESTRICT,
  cruise_name VARCHAR(120) NOT NULL,
  cabin_id BIGINT NOT NULL REFERENCES cruise_cabin(id) ON DELETE RESTRICT,
  cabin_name VARCHAR(120) NOT NULL,
  cabin_short_code VARCHAR(40),
  quantity INTEGER NOT NULL,
  purchase_mode VARCHAR(20) NOT NULL,
  base_price NUMERIC(14, 2) NOT NULL DEFAULT 0,
  requested_price NUMERIC(14, 2) NOT NULL DEFAULT 0,
  discount_reason TEXT,
  status VARCHAR(20) NOT NULL,
  review_comment TEXT,
  reviewed_at TIMESTAMPTZ,
  reviewed_by_user_id BIGINT REFERENCES user_account(id) ON DELETE SET NULL,
  created_by_user_id BIGINT REFERENCES user_account(id) ON DELETE SET NULL,
  submitted_at TIMESTAMPTZ NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE (workspace_id, application_no),
  CHECK (purchase_mode IN ('base', 'discount')),
  CHECK (status IN ('pending', 'approved', 'rejected', 'transferred')),
  CHECK (quantity > 0),
  CHECK (base_price >= 0),
  CHECK (requested_price >= 0)
);

CREATE INDEX IF NOT EXISTS idx_workspace_procurement_inbox_workspace
  ON workspace_procurement_inbox(workspace_id, status, submitted_at DESC);

CREATE INDEX IF NOT EXISTS idx_workspace_procurement_inbox_counterparty
  ON workspace_procurement_inbox(counterparty_workspace_id, submitted_at DESC);

CREATE TABLE IF NOT EXISTS workspace_procurement_receipt (
  id BIGSERIAL PRIMARY KEY,
  workspace_id BIGINT NOT NULL REFERENCES workspace(id) ON DELETE CASCADE,
  counterparty_workspace_id BIGINT REFERENCES workspace(id) ON DELETE SET NULL,
  request_id BIGINT REFERENCES workspace_procurement_request(id) ON DELETE SET NULL,
  inbox_id BIGINT REFERENCES workspace_procurement_inbox(id) ON DELETE SET NULL,
  legacy_application_id BIGINT UNIQUE REFERENCES dealer_procurement_application(id) ON DELETE SET NULL,
  application_no VARCHAR(60) NOT NULL,
  source_legacy_application_id BIGINT REFERENCES dealer_procurement_application(id) ON DELETE SET NULL,
  primary_dealer_id BIGINT NOT NULL REFERENCES dealer_organization(id) ON DELETE RESTRICT,
  primary_dealer_name VARCHAR(120) NOT NULL,
  primary_dealer_code VARCHAR(40) NOT NULL,
  secondary_dealer_id BIGINT NOT NULL REFERENCES dealer_organization(id) ON DELETE RESTRICT,
  secondary_dealer_name VARCHAR(120) NOT NULL,
  secondary_dealer_code VARCHAR(40) NOT NULL,
  itinerary_id BIGINT NOT NULL REFERENCES cruise_itinerary(id) ON DELETE RESTRICT,
  itinerary_name VARCHAR(160) NOT NULL,
  cruise_id BIGINT NOT NULL REFERENCES cruise(id) ON DELETE RESTRICT,
  cruise_name VARCHAR(120) NOT NULL,
  cabin_id BIGINT NOT NULL REFERENCES cruise_cabin(id) ON DELETE RESTRICT,
  cabin_name VARCHAR(120) NOT NULL,
  cabin_short_code VARCHAR(40),
  quantity INTEGER NOT NULL,
  purchase_mode VARCHAR(20) NOT NULL,
  base_price NUMERIC(14, 2) NOT NULL DEFAULT 0,
  requested_price NUMERIC(14, 2) NOT NULL DEFAULT 0,
  discount_reason TEXT,
  status VARCHAR(20) NOT NULL,
  review_comment TEXT,
  reviewed_at TIMESTAMPTZ,
  reviewed_by_user_id BIGINT REFERENCES user_account(id) ON DELETE SET NULL,
  created_by_user_id BIGINT REFERENCES user_account(id) ON DELETE SET NULL,
  submitted_at TIMESTAMPTZ NOT NULL,
  received_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE (workspace_id, application_no),
  CHECK (purchase_mode IN ('base', 'discount')),
  CHECK (status IN ('pending', 'approved', 'rejected', 'transferred')),
  CHECK (quantity > 0),
  CHECK (base_price >= 0),
  CHECK (requested_price >= 0)
);

CREATE INDEX IF NOT EXISTS idx_workspace_procurement_receipt_workspace
  ON workspace_procurement_receipt(workspace_id, status, received_at DESC);

CREATE INDEX IF NOT EXISTS idx_workspace_procurement_receipt_inbox
  ON workspace_procurement_receipt(inbox_id);

CREATE TABLE IF NOT EXISTS workspace_sync_event (
  id BIGSERIAL PRIMARY KEY,
  event_type VARCHAR(40) NOT NULL,
  event_status VARCHAR(20) NOT NULL,
  source_workspace_id BIGINT REFERENCES workspace(id) ON DELETE SET NULL,
  target_workspace_id BIGINT REFERENCES workspace(id) ON DELETE SET NULL,
  aggregate_type VARCHAR(40) NOT NULL,
  aggregate_id BIGINT,
  legacy_application_id BIGINT REFERENCES dealer_procurement_application(id) ON DELETE SET NULL,
  payload JSONB NOT NULL DEFAULT '{}'::jsonb,
  attempt_count INTEGER NOT NULL DEFAULT 1,
  last_error TEXT,
  last_attempt_at TIMESTAMPTZ,
  completed_at TIMESTAMPTZ,
  created_by_user_id BIGINT REFERENCES user_account(id) ON DELETE SET NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CHECK (event_type IN (
    'procurement_request_sync',
    'procurement_review_sync',
    'procurement_transfer_sync',
    'booking_request_sync',
    'booking_confirmation_sync',
    'order_confirmation_sync'
  )),
  CHECK (event_status IN ('pending', 'completed', 'failed')),
  CHECK (aggregate_type IN (
    'procurement_request',
    'procurement_inbox',
    'procurement_receipt',
    'booking_request',
    'booking_inbox',
    'order_confirmation',
    'order_receipt'
  )),
  CHECK (attempt_count > 0)
);

CREATE INDEX IF NOT EXISTS idx_workspace_sync_event_status
  ON workspace_sync_event(event_status, created_at DESC);

CREATE INDEX IF NOT EXISTS idx_workspace_sync_event_workspace
  ON workspace_sync_event(source_workspace_id, target_workspace_id, created_at DESC);

INSERT INTO workspace_procurement_request (
  workspace_id,
  counterparty_workspace_id,
  legacy_application_id,
  application_no,
  source_legacy_application_id,
  primary_dealer_id,
  primary_dealer_name,
  primary_dealer_code,
  secondary_dealer_id,
  secondary_dealer_name,
  secondary_dealer_code,
  itinerary_id,
  itinerary_name,
  cruise_id,
  cruise_name,
  cabin_id,
  cabin_name,
  cabin_short_code,
  quantity,
  purchase_mode,
  base_price,
  requested_price,
  discount_reason,
  status,
  review_comment,
  reviewed_at,
  reviewed_by_user_id,
  created_by_user_id,
  submitted_at,
  created_at,
  updated_at
)
SELECT
  sw.id,
  pw.id,
  a.id,
  a.application_no,
  a.source_application_id,
  a.primary_dealer_id,
  pd.name,
  pd.code,
  a.secondary_dealer_id,
  sd.name,
  sd.code,
  a.itinerary_id,
  i.name,
  i.cruise_id,
  c.name,
  a.cabin_id,
  cc.name,
  cc.short_code,
  a.quantity,
  a.purchase_mode,
  a.base_price,
  a.requested_price,
  a.discount_reason,
  a.status,
  a.review_comment,
  a.reviewed_at,
  a.reviewed_by_user_id,
  a.created_by_user_id,
  a.submitted_at,
  a.created_at,
  a.updated_at
FROM dealer_procurement_application a
INNER JOIN dealer_organization pd ON pd.id = a.primary_dealer_id
INNER JOIN dealer_organization sd ON sd.id = a.secondary_dealer_id
INNER JOIN cruise_itinerary i ON i.id = a.itinerary_id
INNER JOIN cruise c ON c.id = i.cruise_id
INNER JOIN cruise_cabin cc ON cc.id = a.cabin_id
INNER JOIN workspace sw
  ON sw.workspace_type = 'secondary_runtime'
 AND sw.owner_primary_dealer_id = a.primary_dealer_id
 AND sw.owner_secondary_dealer_id = a.secondary_dealer_id
INNER JOIN workspace pw
  ON pw.workspace_type = 'primary_runtime'
 AND pw.owner_primary_dealer_id = a.primary_dealer_id
ON CONFLICT (legacy_application_id)
DO UPDATE SET
  workspace_id = EXCLUDED.workspace_id,
  counterparty_workspace_id = EXCLUDED.counterparty_workspace_id,
  application_no = EXCLUDED.application_no,
  source_legacy_application_id = EXCLUDED.source_legacy_application_id,
  primary_dealer_id = EXCLUDED.primary_dealer_id,
  primary_dealer_name = EXCLUDED.primary_dealer_name,
  primary_dealer_code = EXCLUDED.primary_dealer_code,
  secondary_dealer_id = EXCLUDED.secondary_dealer_id,
  secondary_dealer_name = EXCLUDED.secondary_dealer_name,
  secondary_dealer_code = EXCLUDED.secondary_dealer_code,
  itinerary_id = EXCLUDED.itinerary_id,
  itinerary_name = EXCLUDED.itinerary_name,
  cruise_id = EXCLUDED.cruise_id,
  cruise_name = EXCLUDED.cruise_name,
  cabin_id = EXCLUDED.cabin_id,
  cabin_name = EXCLUDED.cabin_name,
  cabin_short_code = EXCLUDED.cabin_short_code,
  quantity = EXCLUDED.quantity,
  purchase_mode = EXCLUDED.purchase_mode,
  base_price = EXCLUDED.base_price,
  requested_price = EXCLUDED.requested_price,
  discount_reason = EXCLUDED.discount_reason,
  status = EXCLUDED.status,
  review_comment = EXCLUDED.review_comment,
  reviewed_at = EXCLUDED.reviewed_at,
  reviewed_by_user_id = EXCLUDED.reviewed_by_user_id,
  created_by_user_id = EXCLUDED.created_by_user_id,
  submitted_at = EXCLUDED.submitted_at,
  updated_at = EXCLUDED.updated_at;

INSERT INTO workspace_procurement_inbox (
  workspace_id,
  counterparty_workspace_id,
  request_workspace_id,
  source_request_id,
  legacy_application_id,
  application_no,
  source_legacy_application_id,
  primary_dealer_id,
  primary_dealer_name,
  primary_dealer_code,
  secondary_dealer_id,
  secondary_dealer_name,
  secondary_dealer_code,
  itinerary_id,
  itinerary_name,
  cruise_id,
  cruise_name,
  cabin_id,
  cabin_name,
  cabin_short_code,
  quantity,
  purchase_mode,
  base_price,
  requested_price,
  discount_reason,
  status,
  review_comment,
  reviewed_at,
  reviewed_by_user_id,
  created_by_user_id,
  submitted_at,
  created_at,
  updated_at
)
SELECT
  pw.id,
  sw.id,
  sw.id,
  req.id,
  a.id,
  a.application_no,
  a.source_application_id,
  a.primary_dealer_id,
  pd.name,
  pd.code,
  a.secondary_dealer_id,
  sd.name,
  sd.code,
  a.itinerary_id,
  i.name,
  i.cruise_id,
  c.name,
  a.cabin_id,
  cc.name,
  cc.short_code,
  a.quantity,
  a.purchase_mode,
  a.base_price,
  a.requested_price,
  a.discount_reason,
  a.status,
  a.review_comment,
  a.reviewed_at,
  a.reviewed_by_user_id,
  a.created_by_user_id,
  a.submitted_at,
  a.created_at,
  a.updated_at
FROM dealer_procurement_application a
INNER JOIN dealer_organization pd ON pd.id = a.primary_dealer_id
INNER JOIN dealer_organization sd ON sd.id = a.secondary_dealer_id
INNER JOIN cruise_itinerary i ON i.id = a.itinerary_id
INNER JOIN cruise c ON c.id = i.cruise_id
INNER JOIN cruise_cabin cc ON cc.id = a.cabin_id
INNER JOIN workspace sw
  ON sw.workspace_type = 'secondary_runtime'
 AND sw.owner_primary_dealer_id = a.primary_dealer_id
 AND sw.owner_secondary_dealer_id = a.secondary_dealer_id
INNER JOIN workspace pw
  ON pw.workspace_type = 'primary_runtime'
 AND pw.owner_primary_dealer_id = a.primary_dealer_id
LEFT JOIN workspace_procurement_request req ON req.legacy_application_id = a.id
ON CONFLICT (legacy_application_id)
DO UPDATE SET
  workspace_id = EXCLUDED.workspace_id,
  counterparty_workspace_id = EXCLUDED.counterparty_workspace_id,
  request_workspace_id = EXCLUDED.request_workspace_id,
  source_request_id = EXCLUDED.source_request_id,
  application_no = EXCLUDED.application_no,
  source_legacy_application_id = EXCLUDED.source_legacy_application_id,
  primary_dealer_id = EXCLUDED.primary_dealer_id,
  primary_dealer_name = EXCLUDED.primary_dealer_name,
  primary_dealer_code = EXCLUDED.primary_dealer_code,
  secondary_dealer_id = EXCLUDED.secondary_dealer_id,
  secondary_dealer_name = EXCLUDED.secondary_dealer_name,
  secondary_dealer_code = EXCLUDED.secondary_dealer_code,
  itinerary_id = EXCLUDED.itinerary_id,
  itinerary_name = EXCLUDED.itinerary_name,
  cruise_id = EXCLUDED.cruise_id,
  cruise_name = EXCLUDED.cruise_name,
  cabin_id = EXCLUDED.cabin_id,
  cabin_name = EXCLUDED.cabin_name,
  cabin_short_code = EXCLUDED.cabin_short_code,
  quantity = EXCLUDED.quantity,
  purchase_mode = EXCLUDED.purchase_mode,
  base_price = EXCLUDED.base_price,
  requested_price = EXCLUDED.requested_price,
  discount_reason = EXCLUDED.discount_reason,
  status = EXCLUDED.status,
  review_comment = EXCLUDED.review_comment,
  reviewed_at = EXCLUDED.reviewed_at,
  reviewed_by_user_id = EXCLUDED.reviewed_by_user_id,
  created_by_user_id = EXCLUDED.created_by_user_id,
  submitted_at = EXCLUDED.submitted_at,
  updated_at = EXCLUDED.updated_at;

INSERT INTO workspace_procurement_receipt (
  workspace_id,
  counterparty_workspace_id,
  request_id,
  inbox_id,
  legacy_application_id,
  application_no,
  source_legacy_application_id,
  primary_dealer_id,
  primary_dealer_name,
  primary_dealer_code,
  secondary_dealer_id,
  secondary_dealer_name,
  secondary_dealer_code,
  itinerary_id,
  itinerary_name,
  cruise_id,
  cruise_name,
  cabin_id,
  cabin_name,
  cabin_short_code,
  quantity,
  purchase_mode,
  base_price,
  requested_price,
  discount_reason,
  status,
  review_comment,
  reviewed_at,
  reviewed_by_user_id,
  created_by_user_id,
  submitted_at,
  received_at,
  created_at,
  updated_at
)
SELECT
  sw.id,
  pw.id,
  req.id,
  inbox.id,
  a.id,
  a.application_no,
  a.source_application_id,
  a.primary_dealer_id,
  pd.name,
  pd.code,
  a.secondary_dealer_id,
  sd.name,
  sd.code,
  a.itinerary_id,
  i.name,
  i.cruise_id,
  c.name,
  a.cabin_id,
  cc.name,
  cc.short_code,
  a.quantity,
  a.purchase_mode,
  a.base_price,
  a.requested_price,
  a.discount_reason,
  a.status,
  a.review_comment,
  a.reviewed_at,
  a.reviewed_by_user_id,
  a.created_by_user_id,
  a.submitted_at,
  COALESCE(a.reviewed_at, a.updated_at, NOW()),
  a.created_at,
  a.updated_at
FROM dealer_procurement_application a
INNER JOIN dealer_organization pd ON pd.id = a.primary_dealer_id
INNER JOIN dealer_organization sd ON sd.id = a.secondary_dealer_id
INNER JOIN cruise_itinerary i ON i.id = a.itinerary_id
INNER JOIN cruise c ON c.id = i.cruise_id
INNER JOIN cruise_cabin cc ON cc.id = a.cabin_id
INNER JOIN workspace sw
  ON sw.workspace_type = 'secondary_runtime'
 AND sw.owner_primary_dealer_id = a.primary_dealer_id
 AND sw.owner_secondary_dealer_id = a.secondary_dealer_id
INNER JOIN workspace pw
  ON pw.workspace_type = 'primary_runtime'
 AND pw.owner_primary_dealer_id = a.primary_dealer_id
LEFT JOIN workspace_procurement_request req ON req.legacy_application_id = a.id
LEFT JOIN workspace_procurement_inbox inbox ON inbox.legacy_application_id = a.id
WHERE a.status IN ('approved', 'rejected', 'transferred')
ON CONFLICT (legacy_application_id)
DO UPDATE SET
  workspace_id = EXCLUDED.workspace_id,
  counterparty_workspace_id = EXCLUDED.counterparty_workspace_id,
  request_id = EXCLUDED.request_id,
  inbox_id = EXCLUDED.inbox_id,
  application_no = EXCLUDED.application_no,
  source_legacy_application_id = EXCLUDED.source_legacy_application_id,
  primary_dealer_id = EXCLUDED.primary_dealer_id,
  primary_dealer_name = EXCLUDED.primary_dealer_name,
  primary_dealer_code = EXCLUDED.primary_dealer_code,
  secondary_dealer_id = EXCLUDED.secondary_dealer_id,
  secondary_dealer_name = EXCLUDED.secondary_dealer_name,
  secondary_dealer_code = EXCLUDED.secondary_dealer_code,
  itinerary_id = EXCLUDED.itinerary_id,
  itinerary_name = EXCLUDED.itinerary_name,
  cruise_id = EXCLUDED.cruise_id,
  cruise_name = EXCLUDED.cruise_name,
  cabin_id = EXCLUDED.cabin_id,
  cabin_name = EXCLUDED.cabin_name,
  cabin_short_code = EXCLUDED.cabin_short_code,
  quantity = EXCLUDED.quantity,
  purchase_mode = EXCLUDED.purchase_mode,
  base_price = EXCLUDED.base_price,
  requested_price = EXCLUDED.requested_price,
  discount_reason = EXCLUDED.discount_reason,
  status = EXCLUDED.status,
  review_comment = EXCLUDED.review_comment,
  reviewed_at = EXCLUDED.reviewed_at,
  reviewed_by_user_id = EXCLUDED.reviewed_by_user_id,
  created_by_user_id = EXCLUDED.created_by_user_id,
  submitted_at = EXCLUDED.submitted_at,
  received_at = EXCLUDED.received_at,
  updated_at = EXCLUDED.updated_at;
