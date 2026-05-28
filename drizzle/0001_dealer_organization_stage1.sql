CREATE TABLE IF NOT EXISTS dealer_organization (
  id BIGSERIAL PRIMARY KEY,
  name VARCHAR(120) NOT NULL,
  code VARCHAR(40) NOT NULL UNIQUE,
  dealer_type VARCHAR(20) NOT NULL,
  status VARCHAR(20) NOT NULL DEFAULT 'active',
  contact_name VARCHAR(80),
  contact_phone VARCHAR(40),
  contact_email VARCHAR(120),
  remark TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CHECK (dealer_type IN ('primary', 'secondary')),
  CHECK (status IN ('active', 'disabled'))
);

CREATE INDEX IF NOT EXISTS idx_dealer_organization_type ON dealer_organization(dealer_type);
CREATE INDEX IF NOT EXISTS idx_dealer_organization_status ON dealer_organization(status);

CREATE TABLE IF NOT EXISTS dealer_relationship (
  id BIGSERIAL PRIMARY KEY,
  primary_dealer_id BIGINT NOT NULL REFERENCES dealer_organization(id) ON DELETE CASCADE,
  secondary_dealer_id BIGINT NOT NULL REFERENCES dealer_organization(id) ON DELETE CASCADE,
  status VARCHAR(20) NOT NULL DEFAULT 'active',
  cooperation_note TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE (primary_dealer_id, secondary_dealer_id),
  CHECK (status IN ('active', 'disabled')),
  CHECK (primary_dealer_id <> secondary_dealer_id)
);

CREATE INDEX IF NOT EXISTS idx_dealer_relationship_primary ON dealer_relationship(primary_dealer_id);
CREATE INDEX IF NOT EXISTS idx_dealer_relationship_secondary ON dealer_relationship(secondary_dealer_id);
CREATE INDEX IF NOT EXISTS idx_dealer_relationship_status ON dealer_relationship(status);

ALTER TABLE user_account
  ADD COLUMN IF NOT EXISTS dealer_organization_id BIGINT REFERENCES dealer_organization(id) ON DELETE SET NULL;

ALTER TABLE user_account
  ADD COLUMN IF NOT EXISTS dealer_user_type VARCHAR(20);

ALTER TABLE user_account
  DROP CONSTRAINT IF EXISTS user_account_dealer_user_type_check;

ALTER TABLE user_account
  ADD CONSTRAINT user_account_dealer_user_type_check
  CHECK (dealer_user_type IS NULL OR dealer_user_type IN ('primary', 'secondary'));

ALTER TABLE user_account
  DROP CONSTRAINT IF EXISTS user_account_dealer_binding_pair_check;

ALTER TABLE user_account
  ADD CONSTRAINT user_account_dealer_binding_pair_check
  CHECK (
    (dealer_organization_id IS NULL AND dealer_user_type IS NULL)
    OR (dealer_organization_id IS NOT NULL AND dealer_user_type IS NOT NULL)
  );

CREATE INDEX IF NOT EXISTS idx_user_account_dealer_organization_id
  ON user_account(dealer_organization_id);
