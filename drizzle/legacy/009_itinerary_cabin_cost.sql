-- Cabin management cost fields on itinerary

ALTER TABLE cruise_itinerary
  ADD COLUMN IF NOT EXISTS cabin_total_cost NUMERIC(14, 2),
  ADD COLUMN IF NOT EXISTS cabin_cost_files TEXT[];
