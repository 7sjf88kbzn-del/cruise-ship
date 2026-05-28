-- Order confirmations

CREATE TABLE IF NOT EXISTS order_confirmation (
  id BIGSERIAL PRIMARY KEY,
  itinerary_id BIGINT NOT NULL REFERENCES cruise_itinerary(id) ON DELETE CASCADE,
  booking_application_id BIGINT NOT NULL REFERENCES booking_application(id) ON DELETE CASCADE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE (booking_application_id)
);

CREATE INDEX IF NOT EXISTS idx_order_confirmation_itinerary_id
  ON order_confirmation(itinerary_id);
