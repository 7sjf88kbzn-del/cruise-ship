DELETE FROM dealer_itinerary_inventory di
USING dealer_organization d
WHERE d.id = di.dealer_organization_id
  AND d.dealer_type = 'secondary';
