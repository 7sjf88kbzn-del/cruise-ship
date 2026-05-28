ALTER TABLE workspace_sync_event
  ADD COLUMN IF NOT EXISTS legacy_booking_application_id BIGINT REFERENCES booking_application(id) ON DELETE SET NULL;

ALTER TABLE workspace_sync_event
  ADD COLUMN IF NOT EXISTS legacy_order_confirmation_id BIGINT REFERENCES order_confirmation(id) ON DELETE SET NULL;

CREATE INDEX IF NOT EXISTS idx_workspace_sync_event_legacy_booking
  ON workspace_sync_event(legacy_booking_application_id)
  WHERE legacy_booking_application_id IS NOT NULL;

CREATE INDEX IF NOT EXISTS idx_workspace_sync_event_legacy_order
  ON workspace_sync_event(legacy_order_confirmation_id)
  WHERE legacy_order_confirmation_id IS NOT NULL;
