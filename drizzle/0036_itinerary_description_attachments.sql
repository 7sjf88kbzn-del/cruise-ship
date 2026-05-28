ALTER TABLE cruise_itinerary
  ADD COLUMN IF NOT EXISTS description TEXT;

ALTER TABLE cruise_itinerary
  ADD COLUMN IF NOT EXISTS attachments TEXT[] DEFAULT ARRAY[]::TEXT[] NOT NULL;

UPDATE cruise_itinerary
SET attachments = ARRAY[]::TEXT[]
WHERE attachments IS NULL;
