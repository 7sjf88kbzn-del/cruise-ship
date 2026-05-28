CREATE TABLE IF NOT EXISTS dealer_quota_request (
  id BIGSERIAL PRIMARY KEY,
  request_no VARCHAR(40) NOT NULL UNIQUE,
  primary_dealer_id BIGINT NOT NULL REFERENCES dealer_organization(id) ON DELETE CASCADE,
  secondary_dealer_id BIGINT NOT NULL REFERENCES dealer_organization(id) ON DELETE CASCADE,
  itinerary_id BIGINT NOT NULL REFERENCES cruise_itinerary(id) ON DELETE CASCADE,
  status VARCHAR(30) NOT NULL DEFAULT 'pending',
  request_note TEXT,
  review_comment TEXT,
  reviewed_by_user_id BIGINT REFERENCES user_account(id) ON DELETE SET NULL,
  reviewed_at TIMESTAMPTZ,
  source_request_id BIGINT REFERENCES dealer_quota_request(id) ON DELETE SET NULL,
  created_by_user_id BIGINT NOT NULL REFERENCES user_account(id),
  submitted_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CHECK (status IN ('pending', 'partially_reviewed', 'approved', 'rejected', 'transferred'))
);

CREATE INDEX IF NOT EXISTS idx_dealer_quota_request_primary_status
  ON dealer_quota_request(primary_dealer_id, status, submitted_at DESC);

CREATE INDEX IF NOT EXISTS idx_dealer_quota_request_secondary_status
  ON dealer_quota_request(secondary_dealer_id, status, submitted_at DESC);

CREATE INDEX IF NOT EXISTS idx_dealer_quota_request_itinerary
  ON dealer_quota_request(itinerary_id, submitted_at DESC);

ALTER TABLE dealer_procurement_application
  ADD COLUMN IF NOT EXISTS quota_request_id BIGINT REFERENCES dealer_quota_request(id) ON DELETE CASCADE;

CREATE INDEX IF NOT EXISTS idx_dealer_procurement_application_quota_request
  ON dealer_procurement_application(quota_request_id);

INSERT INTO dealer_quota_request (
  request_no,
  primary_dealer_id,
  secondary_dealer_id,
  itinerary_id,
  status,
  review_comment,
  reviewed_by_user_id,
  reviewed_at,
  created_by_user_id,
  submitted_at,
  created_at,
  updated_at
)
SELECT
  a.application_no,
  a.primary_dealer_id,
  a.secondary_dealer_id,
  a.itinerary_id,
  CASE a.status
    WHEN 'pending' THEN 'pending'
    WHEN 'approved' THEN 'approved'
    WHEN 'rejected' THEN 'rejected'
    WHEN 'transferred' THEN 'transferred'
    ELSE 'pending'
  END,
  a.review_comment,
  a.reviewed_by_user_id,
  a.reviewed_at,
  a.created_by_user_id,
  a.submitted_at,
  a.created_at,
  a.updated_at
FROM dealer_procurement_application a
LEFT JOIN dealer_quota_request qr
  ON qr.request_no = a.application_no
WHERE a.quota_request_id IS NULL
  AND qr.id IS NULL;

UPDATE dealer_procurement_application a
SET quota_request_id = qr.id
FROM dealer_quota_request qr
WHERE a.quota_request_id IS NULL
  AND qr.request_no = a.application_no;

UPDATE dealer_quota_request qr
SET source_request_id = src.quota_request_id
FROM dealer_procurement_application a
INNER JOIN dealer_procurement_application src
  ON src.id = a.source_application_id
WHERE qr.request_no = a.application_no
  AND a.source_application_id IS NOT NULL
  AND src.quota_request_id IS NOT NULL
  AND qr.source_request_id IS DISTINCT FROM src.quota_request_id;

ALTER TABLE dealer_procurement_application
  ALTER COLUMN quota_request_id SET NOT NULL;

ALTER TABLE IF EXISTS workspace_procurement_request
  ADD COLUMN IF NOT EXISTS quota_request_id BIGINT,
  ADD COLUMN IF NOT EXISTS quota_request_no VARCHAR(40),
  ADD COLUMN IF NOT EXISTS request_note TEXT;

ALTER TABLE IF EXISTS workspace_procurement_inbox
  ADD COLUMN IF NOT EXISTS quota_request_id BIGINT,
  ADD COLUMN IF NOT EXISTS quota_request_no VARCHAR(40),
  ADD COLUMN IF NOT EXISTS request_note TEXT;

ALTER TABLE IF EXISTS workspace_procurement_receipt
  ADD COLUMN IF NOT EXISTS quota_request_id BIGINT,
  ADD COLUMN IF NOT EXISTS quota_request_no VARCHAR(40),
  ADD COLUMN IF NOT EXISTS request_note TEXT;

CREATE INDEX IF NOT EXISTS idx_workspace_procurement_request_quota_request
  ON workspace_procurement_request(workspace_id, quota_request_id);

CREATE INDEX IF NOT EXISTS idx_workspace_procurement_inbox_quota_request
  ON workspace_procurement_inbox(workspace_id, quota_request_id);

CREATE INDEX IF NOT EXISTS idx_workspace_procurement_receipt_quota_request
  ON workspace_procurement_receipt(workspace_id, quota_request_id);

UPDATE workspace_procurement_request r
SET
  quota_request_id = a.quota_request_id,
  quota_request_no = qr.request_no,
  request_note = qr.request_note
FROM dealer_procurement_application a
INNER JOIN dealer_quota_request qr
  ON qr.id = a.quota_request_id
WHERE r.legacy_application_id = a.id
  AND (
    r.quota_request_id IS DISTINCT FROM a.quota_request_id
    OR r.quota_request_no IS DISTINCT FROM qr.request_no
    OR r.request_note IS DISTINCT FROM qr.request_note
  );

UPDATE workspace_procurement_inbox i
SET
  quota_request_id = a.quota_request_id,
  quota_request_no = qr.request_no,
  request_note = qr.request_note
FROM dealer_procurement_application a
INNER JOIN dealer_quota_request qr
  ON qr.id = a.quota_request_id
WHERE i.legacy_application_id = a.id
  AND (
    i.quota_request_id IS DISTINCT FROM a.quota_request_id
    OR i.quota_request_no IS DISTINCT FROM qr.request_no
    OR i.request_note IS DISTINCT FROM qr.request_note
  );

UPDATE workspace_procurement_receipt r
SET
  quota_request_id = a.quota_request_id,
  quota_request_no = qr.request_no,
  request_note = qr.request_note
FROM dealer_procurement_application a
INNER JOIN dealer_quota_request qr
  ON qr.id = a.quota_request_id
WHERE r.legacy_application_id = a.id
  AND (
    r.quota_request_id IS DISTINCT FROM a.quota_request_id
    OR r.quota_request_no IS DISTINCT FROM qr.request_no
    OR r.request_note IS DISTINCT FROM qr.request_note
  );
