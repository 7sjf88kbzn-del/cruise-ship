-- Cruise route duration and itinerary management

ALTER TABLE cruise_route
  ADD COLUMN IF NOT EXISTS duration_days INTEGER,
  ADD COLUMN IF NOT EXISTS duration_nights INTEGER;

CREATE TABLE IF NOT EXISTS cruise_itinerary (
  id BIGSERIAL PRIMARY KEY,
  name VARCHAR(160) NOT NULL,
  cruise_id BIGINT NOT NULL REFERENCES cruise(id) ON DELETE CASCADE,
  route_id BIGINT NOT NULL REFERENCES cruise_route(id) ON DELETE CASCADE,
  depart_date DATE NOT NULL,
  return_date DATE NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_cruise_itinerary_cruise_id ON cruise_itinerary(cruise_id);
CREATE INDEX IF NOT EXISTS idx_cruise_itinerary_route_id ON cruise_itinerary(route_id);
CREATE INDEX IF NOT EXISTS idx_cruise_itinerary_depart_date ON cruise_itinerary(depart_date);
