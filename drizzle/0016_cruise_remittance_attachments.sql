ALTER TABLE cruise_remittance
  ADD COLUMN attachments TEXT[] DEFAULT ARRAY[]::TEXT[] NOT NULL;
