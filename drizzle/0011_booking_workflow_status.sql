ALTER TABLE booking_application
  ADD COLUMN IF NOT EXISTS workflow_status VARCHAR(20) NOT NULL DEFAULT 'draft';

ALTER TABLE booking_application
  DROP CONSTRAINT IF EXISTS booking_application_workflow_status_check;

ALTER TABLE booking_application
  ADD CONSTRAINT booking_application_workflow_status_check
  CHECK (workflow_status IN ('draft', 'submitted', 'confirmed'));

UPDATE booking_application b
SET workflow_status = CASE
  WHEN EXISTS (
    SELECT 1
    FROM order_confirmation oc
    WHERE oc.booking_application_id = b.id
  ) THEN 'confirmed'
  ELSE 'submitted'
END;

CREATE INDEX IF NOT EXISTS idx_booking_application_workflow_status
  ON booking_application(workflow_status);
