CREATE TABLE IF NOT EXISTS workspace_cruise (
  id BIGSERIAL PRIMARY KEY,
  workspace_id BIGINT NOT NULL REFERENCES workspace(id) ON DELETE CASCADE,
  source_cruise_id BIGINT NOT NULL REFERENCES cruise(id) ON DELETE CASCADE,
  name VARCHAR(120) NOT NULL,
  supplier VARCHAR(120),
  short_code VARCHAR(40),
  depart_city VARCHAR(120),
  return_city VARCHAR(120),
  status VARCHAR(20) NOT NULL DEFAULT 'normal',
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE (workspace_id, source_cruise_id)
);

CREATE INDEX IF NOT EXISTS idx_workspace_cruise_workspace_id
  ON workspace_cruise(workspace_id);

CREATE INDEX IF NOT EXISTS idx_workspace_cruise_source_cruise_id
  ON workspace_cruise(source_cruise_id);

CREATE TABLE IF NOT EXISTS workspace_route (
  id BIGSERIAL PRIMARY KEY,
  workspace_id BIGINT NOT NULL REFERENCES workspace(id) ON DELETE CASCADE,
  source_route_id BIGINT NOT NULL REFERENCES cruise_route(id) ON DELETE CASCADE,
  source_cruise_id BIGINT NOT NULL REFERENCES cruise(id) ON DELETE CASCADE,
  workspace_cruise_id BIGINT NOT NULL REFERENCES workspace_cruise(id) ON DELETE CASCADE,
  name VARCHAR(160) NOT NULL,
  status VARCHAR(20) NOT NULL DEFAULT 'normal',
  duration_days INTEGER,
  duration_nights INTEGER,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE (workspace_id, source_route_id)
);

CREATE INDEX IF NOT EXISTS idx_workspace_route_workspace_id
  ON workspace_route(workspace_id);

CREATE INDEX IF NOT EXISTS idx_workspace_route_source_route_id
  ON workspace_route(source_route_id);

CREATE TABLE IF NOT EXISTS workspace_itinerary (
  id BIGSERIAL PRIMARY KEY,
  workspace_id BIGINT NOT NULL REFERENCES workspace(id) ON DELETE CASCADE,
  source_itinerary_id BIGINT NOT NULL REFERENCES cruise_itinerary(id) ON DELETE CASCADE,
  source_cruise_id BIGINT NOT NULL REFERENCES cruise(id) ON DELETE CASCADE,
  source_route_id BIGINT NOT NULL REFERENCES cruise_route(id) ON DELETE CASCADE,
  workspace_cruise_id BIGINT NOT NULL REFERENCES workspace_cruise(id) ON DELETE CASCADE,
  workspace_route_id BIGINT NOT NULL REFERENCES workspace_route(id) ON DELETE CASCADE,
  name VARCHAR(160) NOT NULL,
  depart_date DATE NOT NULL,
  return_date DATE NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE (workspace_id, source_itinerary_id)
);

CREATE INDEX IF NOT EXISTS idx_workspace_itinerary_workspace_id
  ON workspace_itinerary(workspace_id);

CREATE INDEX IF NOT EXISTS idx_workspace_itinerary_source_itinerary_id
  ON workspace_itinerary(source_itinerary_id);

CREATE TABLE IF NOT EXISTS workspace_cabin (
  id BIGSERIAL PRIMARY KEY,
  workspace_id BIGINT NOT NULL REFERENCES workspace(id) ON DELETE CASCADE,
  source_cabin_id BIGINT NOT NULL REFERENCES cruise_cabin(id) ON DELETE CASCADE,
  source_cruise_id BIGINT NOT NULL REFERENCES cruise(id) ON DELETE CASCADE,
  workspace_cruise_id BIGINT NOT NULL REFERENCES workspace_cruise(id) ON DELETE CASCADE,
  name VARCHAR(120) NOT NULL,
  short_code VARCHAR(40),
  base_price NUMERIC(12, 2),
  cabin_type VARCHAR(20) NOT NULL,
  window_type VARCHAR(20) NOT NULL,
  deck VARCHAR(20),
  status VARCHAR(20) NOT NULL DEFAULT 'normal',
  sort_order INTEGER NOT NULL DEFAULT 0,
  capacity INTEGER NOT NULL DEFAULT 1,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE (workspace_id, source_cabin_id)
);

CREATE INDEX IF NOT EXISTS idx_workspace_cabin_workspace_id
  ON workspace_cabin(workspace_id);

CREATE INDEX IF NOT EXISTS idx_workspace_cabin_source_cabin_id
  ON workspace_cabin(source_cabin_id);

WITH workspace_scope AS (
  SELECT id
  FROM workspace
  WHERE workspace_type IN ('platform_template', 'primary_runtime')
)
INSERT INTO workspace_cruise (
  workspace_id,
  source_cruise_id,
  name,
  supplier,
  short_code,
  depart_city,
  return_city,
  status
)
SELECT
  ws.id,
  c.id,
  c.name,
  c.supplier,
  c.short_code,
  c.depart_city,
  c.return_city,
  c.status
FROM workspace_scope ws
CROSS JOIN cruise c
ON CONFLICT (workspace_id, source_cruise_id)
DO UPDATE SET
  name = EXCLUDED.name,
  supplier = EXCLUDED.supplier,
  short_code = EXCLUDED.short_code,
  depart_city = EXCLUDED.depart_city,
  return_city = EXCLUDED.return_city,
  status = EXCLUDED.status,
  updated_at = NOW();

WITH workspace_scope AS (
  SELECT id
  FROM workspace
  WHERE workspace_type IN ('platform_template', 'primary_runtime')
)
INSERT INTO workspace_route (
  workspace_id,
  source_route_id,
  source_cruise_id,
  workspace_cruise_id,
  name,
  status,
  duration_days,
  duration_nights
)
SELECT
  ws.id,
  r.id,
  r.cruise_id,
  wc.id,
  r.name,
  r.status,
  r.duration_days,
  r.duration_nights
FROM workspace_scope ws
INNER JOIN cruise_route r ON TRUE
INNER JOIN workspace_cruise wc
  ON wc.workspace_id = ws.id
 AND wc.source_cruise_id = r.cruise_id
ON CONFLICT (workspace_id, source_route_id)
DO UPDATE SET
  source_cruise_id = EXCLUDED.source_cruise_id,
  workspace_cruise_id = EXCLUDED.workspace_cruise_id,
  name = EXCLUDED.name,
  status = EXCLUDED.status,
  duration_days = EXCLUDED.duration_days,
  duration_nights = EXCLUDED.duration_nights,
  updated_at = NOW();

WITH workspace_scope AS (
  SELECT id
  FROM workspace
  WHERE workspace_type IN ('platform_template', 'primary_runtime')
)
INSERT INTO workspace_itinerary (
  workspace_id,
  source_itinerary_id,
  source_cruise_id,
  source_route_id,
  workspace_cruise_id,
  workspace_route_id,
  name,
  depart_date,
  return_date
)
SELECT
  ws.id,
  i.id,
  i.cruise_id,
  i.route_id,
  wc.id,
  wr.id,
  i.name,
  i.depart_date,
  i.return_date
FROM workspace_scope ws
INNER JOIN cruise_itinerary i ON TRUE
INNER JOIN workspace_cruise wc
  ON wc.workspace_id = ws.id
 AND wc.source_cruise_id = i.cruise_id
INNER JOIN workspace_route wr
  ON wr.workspace_id = ws.id
 AND wr.source_route_id = i.route_id
ON CONFLICT (workspace_id, source_itinerary_id)
DO UPDATE SET
  source_cruise_id = EXCLUDED.source_cruise_id,
  source_route_id = EXCLUDED.source_route_id,
  workspace_cruise_id = EXCLUDED.workspace_cruise_id,
  workspace_route_id = EXCLUDED.workspace_route_id,
  name = EXCLUDED.name,
  depart_date = EXCLUDED.depart_date,
  return_date = EXCLUDED.return_date,
  updated_at = NOW();

WITH workspace_scope AS (
  SELECT id
  FROM workspace
  WHERE workspace_type IN ('platform_template', 'primary_runtime')
)
INSERT INTO workspace_cabin (
  workspace_id,
  source_cabin_id,
  source_cruise_id,
  workspace_cruise_id,
  name,
  short_code,
  base_price,
  cabin_type,
  window_type,
  deck,
  status,
  sort_order,
  capacity
)
SELECT
  ws.id,
  cc.id,
  cc.cruise_id,
  wc.id,
  cc.name,
  cc.short_code,
  cc.base_price,
  cc.cabin_type,
  cc.window_type,
  cc.deck,
  cc.status,
  cc.sort_order,
  cc.capacity
FROM workspace_scope ws
INNER JOIN cruise_cabin cc ON TRUE
INNER JOIN workspace_cruise wc
  ON wc.workspace_id = ws.id
 AND wc.source_cruise_id = cc.cruise_id
ON CONFLICT (workspace_id, source_cabin_id)
DO UPDATE SET
  source_cruise_id = EXCLUDED.source_cruise_id,
  workspace_cruise_id = EXCLUDED.workspace_cruise_id,
  name = EXCLUDED.name,
  short_code = EXCLUDED.short_code,
  base_price = EXCLUDED.base_price,
  cabin_type = EXCLUDED.cabin_type,
  window_type = EXCLUDED.window_type,
  deck = EXCLUDED.deck,
  status = EXCLUDED.status,
  sort_order = EXCLUDED.sort_order,
  capacity = EXCLUDED.capacity,
  updated_at = NOW();
