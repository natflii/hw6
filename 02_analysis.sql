SELECT gp_segment_id, COUNT(*) AS row_count
FROM team22.team22_taxi
GROUP BY gp_segment_id
ORDER BY gp_segment_id;

SELECT
    z.borough,
    z.zone,
    COUNT(*) AS trip_count
FROM team22.team22_taxi t
JOIN public.taxi_zones z
    ON t.pickup_zone_id = z.location_id
GROUP BY z.borough, z.zone
ORDER BY trip_count DESC
LIMIT 10;

SELECT
    z.borough,
    COUNT(*) AS trip_count,
    ROUND(SUM(t.amount_cents) / 100.0, 2) AS revenue_dollars,
    ROUND(AVG(t.trip_distance), 2) AS avg_distance
FROM team22.team22_taxi t
JOIN public.taxi_zones z
    ON t.pickup_zone_id = z.location_id
GROUP BY z.borough
ORDER BY revenue_dollars DESC;

DROP TABLE IF EXISTS team22.team22_daily;

CREATE TABLE team22.team22_daily AS
SELECT
    pickup_day,
    COUNT(*) AS trip_count,
    SUM(amount_cents) / 100.0 AS revenue,
    AVG(trip_distance) AS avg_distance
FROM team22.team22_taxi
GROUP BY pickup_day
DISTRIBUTED BY (pickup_day);

ANALYZE team22.team22_taxi;
ANALYZE team22.team22_daily;

SELECT *
FROM team22.team22_daily
ORDER BY pickup_day;

SELECT
    pg_size_pretty(pg_total_relation_size('team22.team22_taxi'::regclass)) AS taxi_size,
    pg_size_pretty(pg_total_relation_size('team22.team22_daily'::regclass)) AS daily_size,
    pg_size_pretty(pg_database_size(current_database())) AS database_size;
