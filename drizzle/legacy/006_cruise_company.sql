-- Add company_id to cruise for data isolation

ALTER TABLE IF EXISTS cruise
  ADD COLUMN IF NOT EXISTS company_id BIGINT REFERENCES company(id) ON DELETE SET NULL;

CREATE INDEX IF NOT EXISTS idx_cruise_company_id ON cruise(company_id);
