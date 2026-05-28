-- Supplier information

CREATE TABLE IF NOT EXISTS supplier (
  id BIGSERIAL PRIMARY KEY,
  supplier_name VARCHAR(120) NOT NULL,
  company_name VARCHAR(160) NOT NULL,
  bank_name VARCHAR(160) NOT NULL,
  bank_account VARCHAR(80) NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
