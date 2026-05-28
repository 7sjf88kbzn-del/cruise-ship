-- Add operator and confirmation attachments to booking applications

ALTER TABLE IF EXISTS booking_application
  ADD COLUMN IF NOT EXISTS operator_name VARCHAR(80),
  ADD COLUMN IF NOT EXISTS confirmation_attachments TEXT[];
