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
  sw.id,
  pc.source_cruise_id,
  pc.name,
  pc.supplier,
  pc.short_code,
  pc.depart_city,
  pc.return_city,
  pc.status
FROM workspace sw
INNER JOIN workspace_cruise pc
  ON pc.workspace_id = sw.source_workspace_id
WHERE sw.workspace_type = 'secondary_runtime'
  AND sw.source_workspace_id IS NOT NULL
ON CONFLICT (workspace_id, source_cruise_id)
DO UPDATE SET
  name = EXCLUDED.name,
  supplier = EXCLUDED.supplier,
  short_code = EXCLUDED.short_code,
  depart_city = EXCLUDED.depart_city,
  return_city = EXCLUDED.return_city,
  status = EXCLUDED.status,
  updated_at = NOW();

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
  sw.id,
  pr.source_route_id,
  pr.source_cruise_id,
  tc.id,
  pr.name,
  pr.status,
  pr.duration_days,
  pr.duration_nights
FROM workspace sw
INNER JOIN workspace_route pr
  ON pr.workspace_id = sw.source_workspace_id
INNER JOIN workspace_cruise tc
  ON tc.workspace_id = sw.id
 AND tc.source_cruise_id = pr.source_cruise_id
WHERE sw.workspace_type = 'secondary_runtime'
  AND sw.source_workspace_id IS NOT NULL
ON CONFLICT (workspace_id, source_route_id)
DO UPDATE SET
  source_cruise_id = EXCLUDED.source_cruise_id,
  workspace_cruise_id = EXCLUDED.workspace_cruise_id,
  name = EXCLUDED.name,
  status = EXCLUDED.status,
  duration_days = EXCLUDED.duration_days,
  duration_nights = EXCLUDED.duration_nights,
  updated_at = NOW();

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
  sw.id,
  pi.source_itinerary_id,
  pi.source_cruise_id,
  pi.source_route_id,
  tc.id,
  tr.id,
  pi.name,
  pi.depart_date,
  pi.return_date
FROM workspace sw
INNER JOIN workspace_itinerary pi
  ON pi.workspace_id = sw.source_workspace_id
INNER JOIN workspace_cruise tc
  ON tc.workspace_id = sw.id
 AND tc.source_cruise_id = pi.source_cruise_id
INNER JOIN workspace_route tr
  ON tr.workspace_id = sw.id
 AND tr.source_route_id = pi.source_route_id
WHERE sw.workspace_type = 'secondary_runtime'
  AND sw.source_workspace_id IS NOT NULL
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
  sw.id,
  pc.source_cabin_id,
  pc.source_cruise_id,
  tc.id,
  pc.name,
  pc.short_code,
  pc.base_price,
  pc.cabin_type,
  pc.window_type,
  pc.deck,
  pc.status,
  pc.sort_order,
  pc.capacity
FROM workspace sw
INNER JOIN workspace_cabin pc
  ON pc.workspace_id = sw.source_workspace_id
INNER JOIN workspace_cruise tc
  ON tc.workspace_id = sw.id
 AND tc.source_cruise_id = pc.source_cruise_id
WHERE sw.workspace_type = 'secondary_runtime'
  AND sw.source_workspace_id IS NOT NULL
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

INSERT INTO workspace_cabin_price (
  workspace_id,
  cabin_id,
  price_type,
  amount,
  currency,
  effective_from,
  effective_to
)
SELECT
  sw.id,
  pcp.cabin_id,
  pcp.price_type,
  pcp.amount,
  pcp.currency,
  pcp.effective_from,
  pcp.effective_to
FROM workspace sw
INNER JOIN workspace_cabin_price pcp
  ON pcp.workspace_id = sw.source_workspace_id
WHERE sw.workspace_type = 'secondary_runtime'
  AND sw.source_workspace_id IS NOT NULL
ON CONFLICT (workspace_id, cabin_id, price_type)
DO UPDATE SET
  amount = EXCLUDED.amount,
  currency = EXCLUDED.currency,
  effective_from = EXCLUDED.effective_from,
  effective_to = EXCLUDED.effective_to,
  updated_at = NOW();
