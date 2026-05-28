CREATE TABLE IF NOT EXISTS cruise_random_cabin (
  id BIGSERIAL PRIMARY KEY,
  cruise_id BIGINT NOT NULL REFERENCES cruise(id) ON DELETE CASCADE,
  name VARCHAR(120) NOT NULL,
  short_code VARCHAR(40),
  base_price NUMERIC(12, 2),
  cabin_type VARCHAR(20) NOT NULL,
  window_type VARCHAR(20) NOT NULL,
  capacity INTEGER NOT NULL DEFAULT 1,
  status VARCHAR(20) NOT NULL DEFAULT 'normal',
  sort_order INTEGER NOT NULL DEFAULT 0,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CONSTRAINT uq_cruise_random_cabin_name UNIQUE (cruise_id, name),
  CHECK (base_price IS NULL OR base_price >= 0),
  CHECK (capacity > 0),
  CHECK (cabin_type IN ('interior', 'ocean_view', 'balcony', 'suite', 'premium_suite', 'other')),
  CHECK (window_type IN ('window', 'no_window', 'balcony')),
  CHECK (status IN ('normal', 'disabled', 'closed'))
);

CREATE INDEX IF NOT EXISTS idx_cruise_random_cabin_cruise
  ON cruise_random_cabin(cruise_id, sort_order ASC, id ASC);

CREATE TABLE IF NOT EXISTS cruise_random_cabin_member (
  id BIGSERIAL PRIMARY KEY,
  random_cabin_id BIGINT NOT NULL REFERENCES cruise_random_cabin(id) ON DELETE CASCADE,
  source_cabin_id BIGINT NOT NULL REFERENCES cruise_cabin(id) ON DELETE CASCADE,
  sort_order INTEGER NOT NULL DEFAULT 0,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CONSTRAINT uq_cruise_random_cabin_member_pair UNIQUE (random_cabin_id, source_cabin_id),
  CONSTRAINT uq_cruise_random_cabin_member_source UNIQUE (source_cabin_id)
);

CREATE INDEX IF NOT EXISTS idx_cruise_random_cabin_member_random
  ON cruise_random_cabin_member(random_cabin_id, sort_order ASC, id ASC);

CREATE TABLE IF NOT EXISTS booking_random_cabin_request (
  id BIGSERIAL PRIMARY KEY,
  booking_application_id BIGINT NOT NULL REFERENCES booking_application(id) ON DELETE CASCADE,
  random_cabin_id BIGINT NOT NULL REFERENCES cruise_random_cabin(id) ON DELETE CASCADE,
  quantity INTEGER NOT NULL,
  unit_price NUMERIC(14, 2) NOT NULL DEFAULT 0,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CONSTRAINT uq_booking_random_cabin_request UNIQUE (booking_application_id, random_cabin_id),
  CHECK (quantity > 0),
  CHECK (unit_price >= 0)
);

CREATE INDEX IF NOT EXISTS idx_booking_random_cabin_request_booking
  ON booking_random_cabin_request(booking_application_id, id ASC);

CREATE INDEX IF NOT EXISTS idx_booking_random_cabin_request_random
  ON booking_random_cabin_request(random_cabin_id, booking_application_id);

ALTER TABLE booking_cabin
  ADD COLUMN IF NOT EXISTS random_cabin_request_id BIGINT REFERENCES booking_random_cabin_request(id) ON DELETE SET NULL;

CREATE INDEX IF NOT EXISTS idx_booking_cabin_random_request
  ON booking_cabin(random_cabin_request_id);

ALTER TABLE IF EXISTS workspace_booking_request
  ADD COLUMN IF NOT EXISTS random_cabin_requests JSONB NOT NULL DEFAULT '[]'::jsonb;

ALTER TABLE IF EXISTS workspace_booking_inbox
  ADD COLUMN IF NOT EXISTS random_cabin_requests JSONB NOT NULL DEFAULT '[]'::jsonb;

ALTER TABLE IF EXISTS workspace_order_confirmation
  ADD COLUMN IF NOT EXISTS random_cabin_requests JSONB NOT NULL DEFAULT '[]'::jsonb;

ALTER TABLE IF EXISTS workspace_order_receipt
  ADD COLUMN IF NOT EXISTS random_cabin_requests JSONB NOT NULL DEFAULT '[]'::jsonb;

CREATE TABLE IF NOT EXISTS itinerary_cabin_cost_revision (
  id BIGSERIAL PRIMARY KEY,
  itinerary_id BIGINT NOT NULL REFERENCES cruise_itinerary(id) ON DELETE CASCADE,
  operator_user_id BIGINT REFERENCES user_account(id) ON DELETE SET NULL,
  before_total_cost NUMERIC(14, 2) NOT NULL DEFAULT 0,
  after_total_cost NUMERIC(14, 2) NOT NULL DEFAULT 0,
  reason TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CHECK (before_total_cost >= 0),
  CHECK (after_total_cost >= 0)
);

CREATE INDEX IF NOT EXISTS idx_itinerary_cabin_cost_revision_itinerary
  ON itinerary_cabin_cost_revision(itinerary_id, created_at DESC);
