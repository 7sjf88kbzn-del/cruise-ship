-- Itinerary cabin additions

CREATE TABLE IF NOT EXISTS itinerary_cabin_allocation (
  id BIGSERIAL PRIMARY KEY,
  itinerary_id BIGINT NOT NULL REFERENCES cruise_itinerary(id) ON DELETE CASCADE,
  cabin_id BIGINT NOT NULL REFERENCES cruise_cabin(id) ON DELETE CASCADE,
  quantity INTEGER NOT NULL DEFAULT 0,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE (itinerary_id, cabin_id)
);

CREATE INDEX IF NOT EXISTS idx_itinerary_cabin_allocation_itinerary_id
  ON itinerary_cabin_allocation(itinerary_id);
