ALTER TABLE dealer_organization
  ADD COLUMN IF NOT EXISTS confirmation_logo_file_key TEXT,
  ADD COLUMN IF NOT EXISTS confirmation_company_name TEXT,
  ADD COLUMN IF NOT EXISTS confirmation_bank_name TEXT,
  ADD COLUMN IF NOT EXISTS confirmation_bank_account TEXT;

CREATE TABLE IF NOT EXISTS quota_request_confirmation_document (
  id BIGSERIAL PRIMARY KEY,
  request_source_kind VARCHAR(40) NOT NULL,
  request_ref_id BIGINT NOT NULL,
  primary_dealer_id BIGINT NOT NULL REFERENCES dealer_organization(id) ON DELETE CASCADE,
  template_key VARCHAR(40) NOT NULL DEFAULT 'quota_request_confirmation_v1',
  logo_file_key TEXT,
  source_fingerprint VARCHAR(64) NOT NULL,
  fixed_snapshot JSONB NOT NULL DEFAULT '{}'::jsonb,
  editable_payload JSONB NOT NULL DEFAULT '{}'::jsonb,
  generated_by_user_id BIGINT REFERENCES user_account(id) ON DELETE SET NULL,
  generated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CONSTRAINT quota_request_confirmation_document_source_kind_check CHECK (
    request_source_kind IN ('quota_request', 'legacy_procurement_application')
  ),
  CONSTRAINT quota_request_confirmation_document_source_unique UNIQUE (
    request_source_kind,
    request_ref_id
  )
);

CREATE INDEX IF NOT EXISTS idx_quota_request_confirmation_document_primary_dealer_id
  ON quota_request_confirmation_document (primary_dealer_id);

CREATE INDEX IF NOT EXISTS idx_quota_request_confirmation_document_generated_by_user_id
  ON quota_request_confirmation_document (generated_by_user_id);

CREATE INDEX IF NOT EXISTS idx_quota_request_confirmation_document_generated_at
  ON quota_request_confirmation_document (generated_at DESC);
