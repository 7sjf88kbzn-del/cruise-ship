CREATE EXTENSION IF NOT EXISTS pg_trgm;

CREATE INDEX IF NOT EXISTS idx_cruise_name_trgm
  ON cruise USING gin (lower(name) gin_trgm_ops);

CREATE INDEX IF NOT EXISTS idx_cruise_route_name_trgm
  ON cruise_route USING gin (lower(name) gin_trgm_ops);

CREATE INDEX IF NOT EXISTS idx_cruise_itinerary_name_trgm
  ON cruise_itinerary USING gin (lower(name) gin_trgm_ops);

CREATE INDEX IF NOT EXISTS idx_booking_application_leader_name_trgm
  ON booking_application USING gin (lower(leader_name) gin_trgm_ops);

CREATE INDEX IF NOT EXISTS idx_booking_application_itinerary_created_desc
  ON booking_application(itinerary_id, created_at DESC, id DESC);

CREATE INDEX IF NOT EXISTS idx_booking_application_itinerary_customer_created_desc
  ON booking_application(itinerary_id, customer_type, created_at DESC, id DESC);
