CREATE TABLE IF NOT EXISTS workspace (
  id BIGSERIAL PRIMARY KEY,
  workspace_code VARCHAR(80) NOT NULL UNIQUE,
  workspace_name VARCHAR(160) NOT NULL,
  workspace_type VARCHAR(30) NOT NULL,
  owner_primary_dealer_id BIGINT REFERENCES dealer_organization(id) ON DELETE SET NULL,
  owner_secondary_dealer_id BIGINT REFERENCES dealer_organization(id) ON DELETE SET NULL,
  parent_workspace_id BIGINT REFERENCES workspace(id) ON DELETE SET NULL,
  source_workspace_id BIGINT REFERENCES workspace(id) ON DELETE SET NULL,
  status VARCHAR(20) NOT NULL DEFAULT 'active',
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CHECK (workspace_type IN ('platform_template', 'primary_runtime', 'secondary_runtime')),
  CHECK (status IN ('active', 'disabled'))
);

CREATE INDEX IF NOT EXISTS idx_workspace_type
  ON workspace(workspace_type);

CREATE INDEX IF NOT EXISTS idx_workspace_owner_primary
  ON workspace(owner_primary_dealer_id);

CREATE INDEX IF NOT EXISTS idx_workspace_owner_secondary
  ON workspace(owner_secondary_dealer_id);

CREATE UNIQUE INDEX IF NOT EXISTS uq_workspace_primary_runtime_owner
  ON workspace(owner_primary_dealer_id)
  WHERE workspace_type = 'primary_runtime'
    AND owner_primary_dealer_id IS NOT NULL
    AND owner_secondary_dealer_id IS NULL;

CREATE UNIQUE INDEX IF NOT EXISTS uq_workspace_secondary_runtime_owner_pair
  ON workspace(owner_primary_dealer_id, owner_secondary_dealer_id)
  WHERE workspace_type = 'secondary_runtime'
    AND owner_primary_dealer_id IS NOT NULL
    AND owner_secondary_dealer_id IS NOT NULL;

CREATE TABLE IF NOT EXISTS user_workspace_membership (
  user_id BIGINT NOT NULL REFERENCES user_account(id) ON DELETE CASCADE,
  workspace_id BIGINT NOT NULL REFERENCES workspace(id) ON DELETE CASCADE,
  role_in_workspace VARCHAR(40) NOT NULL DEFAULT 'member',
  is_default BOOLEAN NOT NULL DEFAULT FALSE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  PRIMARY KEY (user_id, workspace_id)
);

CREATE INDEX IF NOT EXISTS idx_user_workspace_membership_workspace_id
  ON user_workspace_membership(workspace_id);

CREATE INDEX IF NOT EXISTS idx_user_workspace_membership_user_id
  ON user_workspace_membership(user_id);

CREATE UNIQUE INDEX IF NOT EXISTS uq_user_workspace_membership_default
  ON user_workspace_membership(user_id)
  WHERE is_default;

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

INSERT INTO workspace (
  workspace_code,
  workspace_name,
  workspace_type,
  owner_primary_dealer_id,
  owner_secondary_dealer_id,
  parent_workspace_id,
  source_workspace_id,
  status
)
SELECT
  'secondary-' || dr.secondary_dealer_id::text || '-from-' || dr.primary_dealer_id::text,
  sd.name || ' · ' || pd.name || ' 二级经营空间',
  'secondary_runtime',
  dr.primary_dealer_id,
  dr.secondary_dealer_id,
  pw.id,
  pw.id,
  CASE WHEN dr.status = 'active' AND pd.status = 'active' AND sd.status = 'active' THEN 'active' ELSE 'disabled' END
FROM dealer_relationship dr
INNER JOIN dealer_organization pd ON pd.id = dr.primary_dealer_id AND pd.dealer_type = 'primary'
INNER JOIN dealer_organization sd ON sd.id = dr.secondary_dealer_id AND sd.dealer_type = 'secondary'
LEFT JOIN workspace pw
  ON pw.workspace_type = 'primary_runtime'
 AND pw.owner_primary_dealer_id = dr.primary_dealer_id
ON CONFLICT (workspace_code)
DO UPDATE SET
  workspace_name = EXCLUDED.workspace_name,
  workspace_type = EXCLUDED.workspace_type,
  owner_primary_dealer_id = EXCLUDED.owner_primary_dealer_id,
  owner_secondary_dealer_id = EXCLUDED.owner_secondary_dealer_id,
  parent_workspace_id = EXCLUDED.parent_workspace_id,
  source_workspace_id = EXCLUDED.source_workspace_id,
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

INSERT INTO user_workspace_membership (
  user_id,
  workspace_id,
  role_in_workspace,
  is_default
)
SELECT
  u.id,
  w.id,
  'member',
  FALSE
FROM user_account u
INNER JOIN workspace w
  ON w.workspace_type = 'secondary_runtime'
 AND w.owner_secondary_dealer_id = u.dealer_organization_id
WHERE u.status = 'active'
  AND u.system_role <> 'admin'
  AND u.dealer_user_type = 'secondary'
  AND u.dealer_organization_id IS NOT NULL
ON CONFLICT (user_id, workspace_id)
DO UPDATE SET
  role_in_workspace = EXCLUDED.role_in_workspace,
  updated_at = NOW();

WITH ranked_secondary AS (
  SELECT
    m.user_id,
    m.workspace_id,
    ROW_NUMBER() OVER (
      PARTITION BY m.user_id
      ORDER BY COALESCE(w.owner_primary_dealer_id, 0) ASC, m.workspace_id ASC
    ) AS rn
  FROM user_workspace_membership m
  INNER JOIN user_account u ON u.id = m.user_id
  INNER JOIN workspace w ON w.id = m.workspace_id
  WHERE u.status = 'active'
    AND u.system_role <> 'admin'
    AND u.dealer_user_type = 'secondary'
    AND w.workspace_type = 'secondary_runtime'
)
UPDATE user_workspace_membership m
SET
  is_default = (ranked_secondary.rn = 1),
  updated_at = NOW()
FROM ranked_secondary
WHERE ranked_secondary.user_id = m.user_id
  AND ranked_secondary.workspace_id = m.workspace_id;
