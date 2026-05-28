CREATE TABLE IF NOT EXISTS workspace_cruise_remittance (
  id BIGSERIAL PRIMARY KEY,
  workspace_id BIGINT NOT NULL REFERENCES workspace(id) ON DELETE CASCADE,
  legacy_remittance_id BIGINT REFERENCES cruise_remittance(id) ON DELETE SET NULL,
  itinerary_id BIGINT NOT NULL REFERENCES cruise_itinerary(id) ON DELETE RESTRICT,
  supplier_id BIGINT REFERENCES supplier(id) ON DELETE SET NULL,
  is_linked BOOLEAN NOT NULL DEFAULT FALSE,
  linked_at TIMESTAMPTZ,
  transaction_time TIMESTAMPTZ NOT NULL,
  credit_amount NUMERIC(14, 2) NOT NULL DEFAULT 0,
  debit_amount NUMERIC(14, 2) NOT NULL DEFAULT 0,
  summary VARCHAR(200),
  counterparty_name VARCHAR(160) NOT NULL,
  counterparty_account VARCHAR(120) NOT NULL,
  attachments TEXT[] NOT NULL DEFAULT ARRAY[]::text[],
  remark TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE (workspace_id, legacy_remittance_id),
  CHECK (credit_amount >= 0),
  CHECK (debit_amount >= 0)
);

CREATE INDEX IF NOT EXISTS idx_workspace_cruise_remittance_workspace
  ON workspace_cruise_remittance(workspace_id, itinerary_id, transaction_time DESC, id DESC);

CREATE INDEX IF NOT EXISTS idx_workspace_cruise_remittance_supplier
  ON workspace_cruise_remittance(workspace_id, supplier_id, is_linked);

INSERT INTO workspace_cruise_remittance (
  workspace_id,
  legacy_remittance_id,
  itinerary_id,
  supplier_id,
  is_linked,
  linked_at,
  transaction_time,
  credit_amount,
  debit_amount,
  summary,
  counterparty_name,
  counterparty_account,
  attachments,
  remark,
  created_at,
  updated_at
)
SELECT
  wi.workspace_id,
  r.id,
  r.itinerary_id,
  r.supplier_id,
  COALESCE(r.is_linked, FALSE),
  r.linked_at,
  r.transaction_time,
  r.credit_amount,
  r.debit_amount,
  r.summary,
  r.counterparty_name,
  r.counterparty_account,
  COALESCE(r.attachments, ARRAY[]::text[]),
  r.remark,
  r.created_at,
  r.updated_at
FROM cruise_remittance r
INNER JOIN workspace_itinerary wi ON wi.source_itinerary_id = r.itinerary_id
INNER JOIN workspace w ON w.id = wi.workspace_id
WHERE w.workspace_type = 'primary_runtime'
ON CONFLICT (workspace_id, legacy_remittance_id)
DO UPDATE SET
  itinerary_id = EXCLUDED.itinerary_id,
  supplier_id = EXCLUDED.supplier_id,
  is_linked = EXCLUDED.is_linked,
  linked_at = EXCLUDED.linked_at,
  transaction_time = EXCLUDED.transaction_time,
  credit_amount = EXCLUDED.credit_amount,
  debit_amount = EXCLUDED.debit_amount,
  summary = EXCLUDED.summary,
  counterparty_name = EXCLUDED.counterparty_name,
  counterparty_account = EXCLUDED.counterparty_account,
  attachments = EXCLUDED.attachments,
  remark = EXCLUDED.remark,
  updated_at = EXCLUDED.updated_at;
