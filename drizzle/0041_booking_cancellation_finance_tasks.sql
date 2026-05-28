ALTER TABLE booking_application
  DROP CONSTRAINT IF EXISTS booking_application_workflow_status_check;

ALTER TABLE booking_application
  ADD CONSTRAINT booking_application_workflow_status_check
  CHECK (workflow_status IN ('draft', 'submitted', 'confirmed', 'cancelled'));

ALTER TABLE booking_application
  ADD COLUMN IF NOT EXISTS cancelled_at TIMESTAMPTZ,
  ADD COLUMN IF NOT EXISTS cancelled_by_user_id BIGINT REFERENCES user_account(id) ON DELETE SET NULL,
  ADD COLUMN IF NOT EXISTS cancel_reason TEXT;

CREATE INDEX IF NOT EXISTS idx_booking_application_cancelled_at
  ON booking_application(cancelled_at)
  WHERE cancelled_at IS NOT NULL;

ALTER TABLE order_confirmation
  ADD COLUMN IF NOT EXISTS cancelled_at TIMESTAMPTZ,
  ADD COLUMN IF NOT EXISTS cancelled_by_user_id BIGINT REFERENCES user_account(id) ON DELETE SET NULL,
  ADD COLUMN IF NOT EXISTS cancel_reason TEXT;

CREATE INDEX IF NOT EXISTS idx_order_confirmation_cancelled_at
  ON order_confirmation(cancelled_at)
  WHERE cancelled_at IS NOT NULL;

ALTER TABLE workspace_booking_request
  DROP CONSTRAINT IF EXISTS workspace_booking_request_workflow_status_check;

ALTER TABLE workspace_booking_request
  ADD CONSTRAINT workspace_booking_request_workflow_status_check
  CHECK (workflow_status IN ('draft', 'submitted', 'confirmed', 'cancelled'));

ALTER TABLE workspace_booking_inbox
  DROP CONSTRAINT IF EXISTS workspace_booking_inbox_workflow_status_check;

ALTER TABLE workspace_booking_inbox
  ADD CONSTRAINT workspace_booking_inbox_workflow_status_check
  CHECK (workflow_status IN ('draft', 'submitted', 'confirmed', 'cancelled'));

ALTER TABLE workspace_order_confirmation
  DROP CONSTRAINT IF EXISTS workspace_order_confirmation_workflow_status_check;

ALTER TABLE workspace_order_confirmation
  ADD CONSTRAINT workspace_order_confirmation_workflow_status_check
  CHECK (workflow_status IN ('submitted', 'confirmed', 'cancelled'));

ALTER TABLE workspace_order_receipt
  DROP CONSTRAINT IF EXISTS workspace_order_receipt_workflow_status_check;

ALTER TABLE workspace_order_receipt
  ADD CONSTRAINT workspace_order_receipt_workflow_status_check
  CHECK (workflow_status IN ('submitted', 'confirmed', 'cancelled'));

CREATE TABLE IF NOT EXISTS booking_cancellation_finance_task (
  id BIGSERIAL PRIMARY KEY,
  booking_application_id BIGINT NOT NULL UNIQUE REFERENCES booking_application(id) ON DELETE CASCADE,
  order_confirmation_id BIGINT REFERENCES order_confirmation(id) ON DELETE SET NULL,
  itinerary_id BIGINT NOT NULL REFERENCES cruise_itinerary(id) ON DELETE CASCADE,
  primary_dealer_id BIGINT REFERENCES dealer_organization(id) ON DELETE SET NULL,
  secondary_dealer_id BIGINT REFERENCES dealer_organization(id) ON DELETE SET NULL,
  booking_source VARCHAR(20) NOT NULL,
  status VARCHAR(20) NOT NULL DEFAULT 'pending',
  handling_method VARCHAR(20),
  cancel_reason TEXT,
  handling_note TEXT,
  cancelled_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  cancelled_by_user_id BIGINT REFERENCES user_account(id) ON DELETE SET NULL,
  resolved_at TIMESTAMPTZ,
  resolved_by_user_id BIGINT REFERENCES user_account(id) ON DELETE SET NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CHECK (booking_source IN ('platform', 'primary', 'secondary')),
  CHECK (status IN ('pending', 'resolved')),
  CHECK (handling_method IS NULL OR handling_method IN ('refund', 'transfer', 'credit', 'manual'))
);

CREATE INDEX IF NOT EXISTS idx_booking_cancellation_finance_task_itinerary
  ON booking_cancellation_finance_task(itinerary_id, status, cancelled_at DESC);

CREATE INDEX IF NOT EXISTS idx_booking_cancellation_finance_task_primary
  ON booking_cancellation_finance_task(primary_dealer_id, status, cancelled_at DESC);
