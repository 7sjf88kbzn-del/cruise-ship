-- Cruise routes & itinerary nodes

CREATE TABLE IF NOT EXISTS cruise_route (
  id BIGSERIAL PRIMARY KEY,
  cruise_id BIGINT NOT NULL REFERENCES cruise(id) ON DELETE CASCADE,
  name VARCHAR(160) NOT NULL,
  status VARCHAR(20) NOT NULL DEFAULT 'normal',
  description TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CHECK (status IN ('normal', 'disabled', 'closed'))
);

CREATE TABLE IF NOT EXISTS cruise_route_node (
  id BIGSERIAL PRIMARY KEY,
  route_id BIGINT NOT NULL REFERENCES cruise_route(id) ON DELETE CASCADE,
  name VARCHAR(160) NOT NULL,
  node_type VARCHAR(30) NOT NULL,
  location VARCHAR(200),
  arrival_time TIMESTAMPTZ,
  depart_time TIMESTAMPTZ,
  meal_provided BOOLEAN NOT NULL DEFAULT FALSE,
  lodging_provided BOOLEAN NOT NULL DEFAULT FALSE,
  transport_provided BOOLEAN NOT NULL DEFAULT FALSE,
  image_urls TEXT[],
  description TEXT,
  sort_order INTEGER NOT NULL DEFAULT 0,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CHECK (node_type IN ('departure', 'sea_cruise', 'shore_excursion', 'return'))
);

CREATE INDEX IF NOT EXISTS idx_cruise_route_cruise_id ON cruise_route(cruise_id);
CREATE INDEX IF NOT EXISTS idx_cruise_route_node_route_id ON cruise_route_node(route_id);
CREATE INDEX IF NOT EXISTS idx_cruise_route_node_order ON cruise_route_node(route_id, sort_order);
