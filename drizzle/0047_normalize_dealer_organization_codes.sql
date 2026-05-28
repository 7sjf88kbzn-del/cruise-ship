UPDATE dealer_organization
SET code = '__TMP__' || id::text;

UPDATE dealer_organization
SET code = CASE dealer_type
  WHEN 'primary' THEN 'PRI' || LPAD(id::text, 6, '0')
  ELSE 'SEC' || LPAD(id::text, 6, '0')
END;
