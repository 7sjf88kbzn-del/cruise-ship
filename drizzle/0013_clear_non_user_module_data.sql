-- Clear test/business data while preserving user/permission data.
-- Preserved tables:
--   user_account
--   user_session
--   role
--   user_role
--   base_permission
--   role_base_permission
--   dealer_organization
-- Notes:
--   1. dealer_organization is intentionally preserved because user accounts can be bound to dealer organizations.
--   2. company is cleared; existing users will have company_id set to NULL first.

UPDATE user_account
SET company_id = NULL
WHERE company_id IS NOT NULL;

DO $$
DECLARE
  target_tables text[] := ARRAY[
    'dealer_inventory_booking_allocation',
    'dealer_inventory_transaction',
    'dealer_inventory_lot',
    'dealer_procurement_application_channel_allocation',
    'dealer_procurement_confirmation_placeholder',
    'dealer_procurement_application',
    'dealer_procurement_rule',
    'dealer_itinerary_inventory',
    'dealer_relationship',
    'customer_payment_link',
    'customer_payment',
    'cruise_remittance',
    'order_confirmation',
    'booking_cost_item',
    'booking_guest',
    'booking_extra_fee',
    'booking_cabin',
    'booking_application',
    'add_cabin_cost_revision',
    'add_cabin_item',
    'add_cabin_batch',
    'itinerary_cabin_allocation',
    'cruise_itinerary',
    'cruise_route_node',
    'cruise_route',
    'cruise_cabin',
    'cruise_dining',
    'cruise_entertainment',
    'cruise_service',
    'supplier',
    'cruise'
  ];
  existing_tables text[];
BEGIN
  SELECT array_agg(format('%I', table_name) ORDER BY array_position(target_tables, table_name))
  INTO existing_tables
  FROM unnest(target_tables) AS table_name
  WHERE to_regclass(format('public.%I', table_name)) IS NOT NULL;

  IF existing_tables IS NOT NULL AND array_length(existing_tables, 1) > 0 THEN
    EXECUTE 'TRUNCATE TABLE ' || array_to_string(existing_tables, ', ') || ' RESTART IDENTITY';
  END IF;
END $$;

DELETE FROM company;
