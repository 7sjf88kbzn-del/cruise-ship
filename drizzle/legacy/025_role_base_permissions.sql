-- Normalize role permissions into base permissions and role mappings

CREATE TABLE IF NOT EXISTS base_permission (
  id BIGSERIAL PRIMARY KEY,
  code VARCHAR(120) NOT NULL UNIQUE,
  name_key VARCHAR(120),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS role_base_permission (
  role_id BIGINT NOT NULL REFERENCES role(id) ON DELETE CASCADE,
  base_permission_id BIGINT NOT NULL REFERENCES base_permission(id) ON DELETE CASCADE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  PRIMARY KEY (role_id, base_permission_id)
);

CREATE INDEX IF NOT EXISTS idx_role_base_permission_base_permission_id
  ON role_base_permission(base_permission_id);

INSERT INTO base_permission (code, name_key)
VALUES
  ('dashboard', 'dashboard'),
  ('itineraryManagement', 'itineraryManagement'),
  ('cabinManagement', 'cabinManagement'),
  ('booking', 'booking'),
  ('orders', 'orders'),
  ('finance', 'finance'),
  ('operationAnalysis', 'operationAnalysis'),
  ('capacity', 'capacity'),
  ('cruises', 'cruises'),
  ('customers', 'customers'),
  ('suppliers', 'suppliers'),
  ('dealerCruiseInventory', 'dealerCruiseInventory'),
  ('dealerCabinBooking', 'dealerCabinBooking'),
  ('approvalFlow', 'approvalFlow'),
  ('auditLog', 'auditLog'),
  ('userManagement', 'userManagement'),
  ('userPermissions', 'userPermissions')
ON CONFLICT (code) DO UPDATE
SET
  name_key = EXCLUDED.name_key,
  updated_at = NOW();

INSERT INTO base_permission (code, name_key)
SELECT legacy_code.code, legacy_code.code
FROM role r
CROSS JOIN LATERAL unnest(COALESCE(r.permission_codes, '{}'::text[])) AS legacy_code(code)
ON CONFLICT (code) DO NOTHING;

INSERT INTO role_base_permission (role_id, base_permission_id)
SELECT DISTINCT r.id, bp.id
FROM role r
CROSS JOIN LATERAL unnest(COALESCE(r.permission_codes, '{}'::text[])) AS legacy_code(code)
INNER JOIN base_permission bp ON bp.code = legacy_code.code
ON CONFLICT (role_id, base_permission_id) DO NOTHING;

CREATE OR REPLACE FUNCTION sync_role_base_permissions_from_codes()
RETURNS TRIGGER AS $$
BEGIN
  IF pg_trigger_depth() > 1 THEN
    RETURN NEW;
  END IF;

  DELETE FROM role_base_permission WHERE role_id = NEW.id;

  IF COALESCE(array_length(NEW.permission_codes, 1), 0) = 0 THEN
    RETURN NEW;
  END IF;

  INSERT INTO base_permission (code, name_key)
  SELECT DISTINCT next_code.code, next_code.code
  FROM unnest(COALESCE(NEW.permission_codes, '{}'::text[])) AS next_code(code)
  ON CONFLICT (code) DO NOTHING;

  INSERT INTO role_base_permission (role_id, base_permission_id)
  SELECT NEW.id, bp.id
  FROM base_permission bp
  WHERE bp.code = ANY(NEW.permission_codes)
  ON CONFLICT (role_id, base_permission_id) DO NOTHING;

  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION sync_role_permission_codes_from_base_permissions()
RETURNS TRIGGER AS $$
DECLARE
  target_role_id BIGINT;
BEGIN
  IF pg_trigger_depth() > 1 THEN
    RETURN COALESCE(NEW, OLD);
  END IF;

  target_role_id := COALESCE(NEW.role_id, OLD.role_id);

  UPDATE role
  SET
    permission_codes = COALESCE(
      (
        SELECT array_agg(bp.code ORDER BY bp.code)
        FROM role_base_permission rbp
        INNER JOIN base_permission bp ON bp.id = rbp.base_permission_id
        WHERE rbp.role_id = target_role_id
      ),
      '{}'::text[]
    ),
    updated_at = NOW()
  WHERE id = target_role_id;

  RETURN COALESCE(NEW, OLD);
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_role_sync_base_permissions_from_codes ON role;
CREATE TRIGGER trg_role_sync_base_permissions_from_codes
AFTER INSERT OR UPDATE OF permission_codes ON role
FOR EACH ROW
EXECUTE FUNCTION sync_role_base_permissions_from_codes();

DROP TRIGGER IF EXISTS trg_role_sync_permission_codes_from_base_permissions ON role_base_permission;
CREATE TRIGGER trg_role_sync_permission_codes_from_base_permissions
AFTER INSERT OR UPDATE OR DELETE ON role_base_permission
FOR EACH ROW
EXECUTE FUNCTION sync_role_permission_codes_from_base_permissions();
