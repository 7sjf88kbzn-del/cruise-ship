-- PostgreSQL schema v0.1 (cruise module only)

CREATE TABLE IF NOT EXISTS cruise (
  id BIGSERIAL PRIMARY KEY,
  name VARCHAR(120) NOT NULL,
  english_name VARCHAR(120),
  supplier VARCHAR(120),
  short_code VARCHAR(40),
  depart_city VARCHAR(120),
  return_city VARCHAR(120),
  tonnage NUMERIC(12, 2),
  passenger_capacity INTEGER,
  length NUMERIC(10, 2),
  width NUMERIC(10, 2),
  room_count INTEGER,
  deck_count INTEGER,
  speed NUMERIC(8, 2),
  maiden_voyage_date DATE,
  refurbish_date DATE,
  description TEXT,
  image_urls TEXT[],
  status VARCHAR(20) NOT NULL DEFAULT 'normal',
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CHECK (status IN ('normal', 'disabled', 'closed'))
);

CREATE TABLE IF NOT EXISTS cruise_cabin (
  id BIGSERIAL PRIMARY KEY,
  cruise_id BIGINT NOT NULL REFERENCES cruise(id) ON DELETE CASCADE,
  name VARCHAR(120) NOT NULL,
  short_code VARCHAR(40),
  cabin_type VARCHAR(20) NOT NULL,
  window_type VARCHAR(20) NOT NULL,
  area NUMERIC(10, 2),
  balcony_area NUMERIC(10, 2),
  capacity_max INTEGER,
  capacity_min INTEGER,
  deck VARCHAR(20),
  status VARCHAR(20) NOT NULL DEFAULT 'normal',
  image_urls TEXT[],
  sort_order INTEGER NOT NULL DEFAULT 0,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CHECK (cabin_type IN ('interior', 'ocean_view', 'balcony', 'suite', 'premium_suite', 'other')),
  CHECK (window_type IN ('window', 'no_window', 'balcony')),
  CHECK (status IN ('normal', 'disabled', 'closed'))
);

CREATE TABLE IF NOT EXISTS cruise_dining (
  id BIGSERIAL PRIMARY KEY,
  cruise_id BIGINT NOT NULL REFERENCES cruise(id) ON DELETE CASCADE,
  name VARCHAR(120) NOT NULL,
  english_name VARCHAR(120),
  capacity INTEGER,
  cost_type VARCHAR(20) NOT NULL,
  status VARCHAR(20) NOT NULL DEFAULT 'normal',
  image_urls TEXT[],
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CHECK (cost_type IN ('free', 'paid', 'ordered', 'other')),
  CHECK (status IN ('normal', 'disabled', 'closed'))
);

CREATE TABLE IF NOT EXISTS cruise_entertainment (
  id BIGSERIAL PRIMARY KEY,
  cruise_id BIGINT NOT NULL REFERENCES cruise(id) ON DELETE CASCADE,
  name VARCHAR(120) NOT NULL,
  english_name VARCHAR(120),
  capacity INTEGER,
  cost_type VARCHAR(20) NOT NULL,
  status VARCHAR(20) NOT NULL DEFAULT 'normal',
  image_urls TEXT[],
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CHECK (cost_type IN ('free', 'paid', 'ordered', 'other')),
  CHECK (status IN ('normal', 'disabled', 'closed'))
);

CREATE TABLE IF NOT EXISTS cruise_service (
  id BIGSERIAL PRIMARY KEY,
  cruise_id BIGINT NOT NULL REFERENCES cruise(id) ON DELETE CASCADE,
  name VARCHAR(120) NOT NULL,
  cost_type VARCHAR(20) NOT NULL,
  deck VARCHAR(20),
  status VARCHAR(20) NOT NULL DEFAULT 'normal',
  image_urls TEXT[],
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CHECK (cost_type IN ('free', 'paid', 'ordered', 'other')),
  CHECK (status IN ('normal', 'disabled', 'closed'))
);

CREATE INDEX IF NOT EXISTS idx_cruise_status ON cruise(status);
CREATE INDEX IF NOT EXISTS idx_cruise_cabin_cruise_id ON cruise_cabin(cruise_id);
CREATE INDEX IF NOT EXISTS idx_cruise_dining_cruise_id ON cruise_dining(cruise_id);
CREATE INDEX IF NOT EXISTS idx_cruise_entertainment_cruise_id ON cruise_entertainment(cruise_id);
CREATE INDEX IF NOT EXISTS idx_cruise_service_cruise_id ON cruise_service(cruise_id);
