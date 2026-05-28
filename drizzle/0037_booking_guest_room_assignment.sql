CREATE TABLE IF NOT EXISTS booking_guest_room_assignment (
  id BIGSERIAL PRIMARY KEY,
  booking_application_id BIGINT NOT NULL REFERENCES booking_application(id) ON DELETE CASCADE,
  booking_guest_id BIGINT NOT NULL REFERENCES booking_guest(id) ON DELETE CASCADE,
  cabin_id BIGINT REFERENCES cruise_cabin(id) ON DELETE CASCADE,
  random_cabin_request_id BIGINT REFERENCES booking_random_cabin_request(id) ON DELETE CASCADE,
  room_index INTEGER NOT NULL,
  slot_index INTEGER NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CONSTRAINT booking_guest_room_assignment_scope_check CHECK (
    (cabin_id IS NOT NULL AND random_cabin_request_id IS NULL)
    OR (cabin_id IS NULL AND random_cabin_request_id IS NOT NULL)
  ),
  CONSTRAINT booking_guest_room_assignment_room_index_check CHECK (room_index > 0),
  CONSTRAINT booking_guest_room_assignment_slot_index_check CHECK (slot_index > 0),
  CONSTRAINT booking_guest_room_assignment_guest_unique UNIQUE (booking_guest_id)
);

CREATE INDEX IF NOT EXISTS idx_booking_guest_room_assignment_booking_id
  ON booking_guest_room_assignment(booking_application_id);

CREATE INDEX IF NOT EXISTS idx_booking_guest_room_assignment_cabin_id
  ON booking_guest_room_assignment(cabin_id);

CREATE INDEX IF NOT EXISTS idx_booking_guest_room_assignment_random_request_id
  ON booking_guest_room_assignment(random_cabin_request_id);

CREATE UNIQUE INDEX IF NOT EXISTS uk_booking_guest_room_assignment_direct_slot
  ON booking_guest_room_assignment(booking_application_id, cabin_id, room_index, slot_index)
  WHERE random_cabin_request_id IS NULL;

CREATE UNIQUE INDEX IF NOT EXISTS uk_booking_guest_room_assignment_random_slot
  ON booking_guest_room_assignment(booking_application_id, random_cabin_request_id, room_index, slot_index)
  WHERE random_cabin_request_id IS NOT NULL;

ALTER TABLE IF EXISTS workspace_booking_request
  ADD COLUMN IF NOT EXISTS guest_assignments JSONB NOT NULL DEFAULT '[]'::jsonb;

ALTER TABLE IF EXISTS workspace_booking_inbox
  ADD COLUMN IF NOT EXISTS guest_assignments JSONB NOT NULL DEFAULT '[]'::jsonb;

ALTER TABLE IF EXISTS workspace_order_confirmation
  ADD COLUMN IF NOT EXISTS guest_assignments JSONB NOT NULL DEFAULT '[]'::jsonb;

ALTER TABLE IF EXISTS workspace_order_receipt
  ADD COLUMN IF NOT EXISTS guest_assignments JSONB NOT NULL DEFAULT '[]'::jsonb;
