-- Booking applications and related details

CREATE TABLE IF NOT EXISTS booking_application (
  id BIGSERIAL PRIMARY KEY,
  itinerary_id BIGINT NOT NULL REFERENCES cruise_itinerary(id) ON DELETE CASCADE,
  customer_type VARCHAR(20) NOT NULL,
  leader_name VARCHAR(80) NOT NULL,
  leader_contact VARCHAR(80) NOT NULL,
  party_size INTEGER NOT NULL DEFAULT 0,
  cabin_total_count INTEGER NOT NULL DEFAULT 0,
  total_price NUMERIC(14, 2) NOT NULL DEFAULT 0,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CHECK (customer_type IN ('direct', 'peer'))
);

CREATE TABLE IF NOT EXISTS booking_cabin (
  id BIGSERIAL PRIMARY KEY,
  booking_application_id BIGINT NOT NULL REFERENCES booking_application(id) ON DELETE CASCADE,
  cabin_id BIGINT NOT NULL REFERENCES cruise_cabin(id) ON DELETE CASCADE,
  quantity INTEGER NOT NULL DEFAULT 0,
  unit_price NUMERIC(14, 2) NOT NULL DEFAULT 0,
  is_assigned BOOLEAN NOT NULL DEFAULT FALSE,
  remark TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS booking_guest (
  id BIGSERIAL PRIMARY KEY,
  booking_application_id BIGINT NOT NULL REFERENCES booking_application(id) ON DELETE CASCADE,
  name VARCHAR(80) NOT NULL,
  contact VARCHAR(80),
  id_card VARCHAR(40),
  passport VARCHAR(40),
  attachments TEXT[],
  remark TEXT,
  sort_order INTEGER NOT NULL DEFAULT 0,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS booking_extra_fee (
  id BIGSERIAL PRIMARY KEY,
  booking_application_id BIGINT NOT NULL REFERENCES booking_application(id) ON DELETE CASCADE,
  fee_name VARCHAR(120) NOT NULL,
  amount NUMERIC(14, 2) NOT NULL DEFAULT 0,
  attachments TEXT[],
  remark TEXT,
  sort_order INTEGER NOT NULL DEFAULT 0,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_booking_application_itinerary_id
  ON booking_application(itinerary_id);
CREATE INDEX IF NOT EXISTS idx_booking_cabin_booking_id
  ON booking_cabin(booking_application_id);
CREATE INDEX IF NOT EXISTS idx_booking_cabin_cabin_id
  ON booking_cabin(cabin_id);
CREATE INDEX IF NOT EXISTS idx_booking_guest_booking_id
  ON booking_guest(booking_application_id);
CREATE INDEX IF NOT EXISTS idx_booking_extra_fee_booking_id
  ON booking_extra_fee(booking_application_id);
