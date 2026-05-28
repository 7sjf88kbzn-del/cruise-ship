CREATE TABLE IF NOT EXISTS workspace_cabin_price (
  id BIGSERIAL PRIMARY KEY,
  workspace_id BIGINT NOT NULL REFERENCES workspace(id) ON DELETE CASCADE,
  cabin_id BIGINT NOT NULL REFERENCES cruise_cabin(id) ON DELETE CASCADE,
  price_type VARCHAR(30) NOT NULL,
  amount NUMERIC(12, 2),
  currency VARCHAR(10) NOT NULL DEFAULT 'CNY',
  effective_from DATE NOT NULL DEFAULT CURRENT_DATE,
  effective_to DATE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE (workspace_id, cabin_id, price_type),
  CHECK (price_type IN ('procurement_base', 'sales_base', 'internal_settlement'))
);

CREATE INDEX IF NOT EXISTS idx_workspace_cabin_price_workspace
  ON workspace_cabin_price(workspace_id);

CREATE INDEX IF NOT EXISTS idx_workspace_cabin_price_cabin
  ON workspace_cabin_price(cabin_id);

INSERT INTO workspace_cabin_price (
  workspace_id,
  cabin_id,
  price_type,
  amount,
  currency,
  effective_from
)
SELECT
  w.id,
  cc.id,
  'procurement_base',
  cc.base_price,
  'CNY',
  CURRENT_DATE
FROM workspace w
INNER JOIN cruise_cabin cc ON TRUE
WHERE w.workspace_type = 'primary_runtime'
ON CONFLICT (workspace_id, cabin_id, price_type)
DO NOTHING;
