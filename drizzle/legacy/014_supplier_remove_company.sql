-- Remove company scoping from supplier list

DROP INDEX IF EXISTS idx_supplier_company_id;

ALTER TABLE IF EXISTS supplier
  DROP COLUMN IF EXISTS company_id;
