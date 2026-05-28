CREATE TABLE IF NOT EXISTS workspace_customer_payment (
  id BIGSERIAL PRIMARY KEY,
  workspace_id BIGINT NOT NULL REFERENCES workspace(id) ON DELETE CASCADE,
  legacy_payment_id BIGINT REFERENCES customer_payment(id) ON DELETE SET NULL,
  itinerary_id BIGINT NOT NULL REFERENCES cruise_itinerary(id) ON DELETE RESTRICT,
  customer_name VARCHAR(120) NOT NULL,
  payment_date DATE NOT NULL,
  amount NUMERIC(14, 2) NOT NULL DEFAULT 0,
  project VARCHAR(80) NOT NULL,
  attachments TEXT[] NOT NULL DEFAULT ARRAY[]::text[],
  remark TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE (workspace_id, legacy_payment_id),
  CHECK (amount >= 0)
);

CREATE INDEX IF NOT EXISTS idx_workspace_customer_payment_workspace
  ON workspace_customer_payment(workspace_id, itinerary_id, payment_date DESC, id DESC);

CREATE TABLE IF NOT EXISTS workspace_customer_payment_link (
  id BIGSERIAL PRIMARY KEY,
  workspace_id BIGINT NOT NULL REFERENCES workspace(id) ON DELETE CASCADE,
  payment_id BIGINT NOT NULL REFERENCES workspace_customer_payment(id) ON DELETE CASCADE,
  legacy_payment_id BIGINT REFERENCES customer_payment(id) ON DELETE SET NULL,
  order_confirmation_id BIGINT NOT NULL REFERENCES workspace_order_confirmation(id) ON DELETE CASCADE,
  legacy_order_confirmation_id BIGINT REFERENCES order_confirmation(id) ON DELETE SET NULL,
  amount NUMERIC(14, 2) NOT NULL DEFAULT 0,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE (payment_id, order_confirmation_id),
  UNIQUE (workspace_id, legacy_payment_id, legacy_order_confirmation_id),
  CHECK (amount > 0)
);

CREATE INDEX IF NOT EXISTS idx_workspace_customer_payment_link_workspace
  ON workspace_customer_payment_link(workspace_id, legacy_order_confirmation_id, payment_id);

CREATE INDEX IF NOT EXISTS idx_workspace_customer_payment_link_payment
  ON workspace_customer_payment_link(payment_id);

WITH scoped_payments AS (
  SELECT
    p.id AS legacy_payment_id,
    MIN(woc.workspace_id) AS workspace_id
  FROM customer_payment p
  INNER JOIN customer_payment_link l ON l.payment_id = p.id
  INNER JOIN workspace_order_confirmation woc
    ON woc.legacy_order_confirmation_id = l.order_confirmation_id
  GROUP BY p.id
  HAVING COUNT(DISTINCT woc.workspace_id) = 1
)
INSERT INTO workspace_customer_payment (
  workspace_id,
  legacy_payment_id,
  itinerary_id,
  customer_name,
  payment_date,
  amount,
  project,
  attachments,
  remark,
  created_at,
  updated_at
)
SELECT
  sp.workspace_id,
  p.id,
  p.itinerary_id,
  p.customer_name,
  p.payment_date,
  p.amount,
  p.project,
  COALESCE(p.attachments, ARRAY[]::text[]),
  p.remark,
  p.created_at,
  p.updated_at
FROM scoped_payments sp
INNER JOIN customer_payment p ON p.id = sp.legacy_payment_id
ON CONFLICT (workspace_id, legacy_payment_id)
DO UPDATE SET
  itinerary_id = EXCLUDED.itinerary_id,
  customer_name = EXCLUDED.customer_name,
  payment_date = EXCLUDED.payment_date,
  amount = EXCLUDED.amount,
  project = EXCLUDED.project,
  attachments = EXCLUDED.attachments,
  remark = EXCLUDED.remark,
  updated_at = EXCLUDED.updated_at;

WITH scoped_payment_links AS (
  SELECT
    wcp.workspace_id,
    wcp.id AS workspace_payment_id,
    wcp.legacy_payment_id,
    woc.id AS workspace_order_confirmation_id,
    woc.legacy_order_confirmation_id,
    l.amount
  FROM workspace_customer_payment wcp
  INNER JOIN customer_payment_link l ON l.payment_id = wcp.legacy_payment_id
  INNER JOIN workspace_order_confirmation woc
    ON woc.workspace_id = wcp.workspace_id
   AND woc.legacy_order_confirmation_id = l.order_confirmation_id
)
INSERT INTO workspace_customer_payment_link (
  workspace_id,
  payment_id,
  legacy_payment_id,
  order_confirmation_id,
  legacy_order_confirmation_id,
  amount,
  created_at,
  updated_at
)
SELECT
  spl.workspace_id,
  spl.workspace_payment_id,
  spl.legacy_payment_id,
  spl.workspace_order_confirmation_id,
  spl.legacy_order_confirmation_id,
  spl.amount,
  NOW(),
  NOW()
FROM scoped_payment_links spl
ON CONFLICT (payment_id, order_confirmation_id)
DO UPDATE SET
  legacy_payment_id = EXCLUDED.legacy_payment_id,
  legacy_order_confirmation_id = EXCLUDED.legacy_order_confirmation_id,
  amount = EXCLUDED.amount,
  updated_at = NOW();
