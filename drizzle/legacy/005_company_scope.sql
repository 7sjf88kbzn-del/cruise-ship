-- Align company access scope to data scope semantics

ALTER TABLE IF EXISTS company
  DROP CONSTRAINT IF EXISTS company_access_scope_check;

ALTER TABLE IF EXISTS company
  ADD CONSTRAINT company_access_scope_check CHECK (access_scope IN ('all', 'own'));

UPDATE company
SET access_scope = 'own'
WHERE access_scope = 'custom' OR access_scope IS NULL;
