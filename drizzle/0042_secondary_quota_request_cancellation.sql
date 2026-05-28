ALTER TABLE dealer_procurement_application
  DROP CONSTRAINT IF EXISTS dealer_procurement_application_status_check;

ALTER TABLE dealer_procurement_application
  ADD CONSTRAINT dealer_procurement_application_status_check
  CHECK (status IN ('pending', 'approved', 'rejected', 'transferred', 'cancelled'));

ALTER TABLE dealer_quota_request
  DROP CONSTRAINT IF EXISTS dealer_quota_request_status_check;

ALTER TABLE dealer_quota_request
  ADD CONSTRAINT dealer_quota_request_status_check
  CHECK (status IN ('pending', 'partially_reviewed', 'approved', 'rejected', 'transferred', 'cancelled'));

ALTER TABLE workspace_procurement_request
  DROP CONSTRAINT IF EXISTS workspace_procurement_request_status_check;

ALTER TABLE workspace_procurement_request
  ADD CONSTRAINT workspace_procurement_request_status_check
  CHECK (status IN ('pending', 'approved', 'rejected', 'transferred', 'cancelled'));

ALTER TABLE workspace_procurement_inbox
  DROP CONSTRAINT IF EXISTS workspace_procurement_inbox_status_check;

ALTER TABLE workspace_procurement_inbox
  ADD CONSTRAINT workspace_procurement_inbox_status_check
  CHECK (status IN ('pending', 'approved', 'rejected', 'transferred', 'cancelled'));

ALTER TABLE workspace_procurement_receipt
  DROP CONSTRAINT IF EXISTS workspace_procurement_receipt_status_check;

ALTER TABLE workspace_procurement_receipt
  ADD CONSTRAINT workspace_procurement_receipt_status_check
  CHECK (status IN ('pending', 'approved', 'rejected', 'transferred', 'cancelled'));
