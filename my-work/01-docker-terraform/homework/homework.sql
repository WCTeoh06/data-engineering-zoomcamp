-- Module 1 homework: Q3–Q6 (green taxi, November 2025)

-- Q3. Trips in November 2025 with trip_distance <= 1 mile
SELECT COUNT(*) AS short_trips
FROM green_taxi_2025_11
WHERE lpep_pickup_datetime >= '2025-11-01'
  AND lpep_pickup_datetime <  '2025-12-01'
  AND trip_distance <= 1;

-- Q4. Pickup day with the longest trip (ignore trips >= 100 miles)
SELECT DATE(lpep_pickup_datetime) AS pickup_day, MAX(trip_distance) AS longest
FROM green_taxi_2025_11
WHERE trip_distance < 100
GROUP BY 1
ORDER BY longest DESC
LIMIT 1;

-- Q5. Pickup zone with the largest total_amount on 2025-11-18
SELECT z.zone, SUM(t.total_amount) AS total
FROM green_taxi_2025_11 t
JOIN taxi_zones z ON t."PULocationID" = z.locationid
WHERE DATE(t.lpep_pickup_datetime) = '2025-11-18'
GROUP BY 1
ORDER BY total DESC
LIMIT 1;

-- Q6. For pickups in "East Harlem North", the drop-off zone with the largest tip
SELECT zdo.zone AS dropoff_zone, MAX(t.tip_amount) AS largest_tip
FROM green_taxi_2025_11 t
JOIN taxi_zones zpu ON t."PULocationID" = zpu.locationid
JOIN taxi_zones zdo ON t."DOLocationID" = zdo.locationid
WHERE zpu.zone = 'East Harlem North'
  AND t.lpep_pickup_datetime >= '2025-11-01'
  AND t.lpep_pickup_datetime <  '2025-12-01'
GROUP BY 1
ORDER BY largest_tip DESC
LIMIT 1;
