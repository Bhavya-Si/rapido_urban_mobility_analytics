-- ANALYTICS VIEWS
-- Peak vs Off-Peak Classification
CREATE VIEW ride_time_band AS
SELECT
    ride_id,
    CASE
        WHEN EXTRACT(HOUR FROM ride_time) BETWEEN 8 AND 11
          OR EXTRACT(HOUR FROM ride_time) BETWEEN 17 AND 21
        THEN 'Peak'
        ELSE 'Off-Peak'
    END AS time_band
FROM rides_fact;
SELECT * FROM ride_time_band;

-- DERIVED CONGESTION INDEX
CREATE VIEW congestion_index AS
SELECT
    source_id,
    EXTRACT(HOUR FROM ride_time) AS hour_of_day,
    AVG(duration_minutes / NULLIF(distance_km, 0)) AS congestion_score
FROM rides_fact
WHERE ride_status = 'completed'
GROUP BY source_id, hour_of_day;
SELECT * FROM congestion_index;


-- URBAN MOBILITY ANALYTICS

-- DEMAND & TIME-BASED ANALYSIS
-- Hourly ride demand distribution
SELECT
    EXTRACT(HOUR FROM ride_time) AS hour_of_day,
    COUNT(*) AS total_rides
FROM rides_fact
GROUP BY hour_of_day
ORDER BY hour_of_day;

-- Peak vs off-peak ride volume
SELECT
    rtb.time_band,
    COUNT(*) AS ride_count
FROM rides_fact rf
JOIN ride_time_band rtb ON rf.ride_id = rtb.ride_id
GROUP BY rtb.time_band;

-- Day-wise demand trend
SELECT
    ride_date,
    COUNT(*) AS total_rides
FROM rides_fact
GROUP BY ride_date
ORDER BY ride_date;

-- PRICING & REVENUE ANALYTICS
-- Average fare per km by service type
SELECT
    s.service_name,
    AVG(f.total_fare / NULLIF(r.distance_km,0)) AS avg_fare_per_km
FROM rides_fact r
JOIN fare_fact f ON r.ride_id = f.ride_id
JOIN services_dim s ON r.service_id = s.service_id
WHERE r.ride_status = 'completed'
GROUP BY s.service_name;

-- Peak vs off-peak pricing efficiency
SELECT
    rtb.time_band,
    AVG(f.total_fare / NULLIF(r.distance_km,0)) AS fare_per_km,
    AVG(f.total_fare / NULLIF(r.duration_minutes,0)) AS fare_per_min
FROM rides_fact r
JOIN fare_fact f ON r.ride_id = f.ride_id
JOIN ride_time_band rtb ON r.ride_id = rtb.ride_id
WHERE r.ride_status = 'completed'
GROUP BY rtb.time_band;

-- Revenue contribution by service
SELECT
    s.service_name,
    SUM(f.total_fare) AS total_revenue
FROM rides_fact r
JOIN fare_fact f ON r.ride_id = f.ride_id
JOIN services_dim s ON r.service_id = s.service_id
WHERE r.ride_status = 'completed'
GROUP BY s.service_name
ORDER BY total_revenue DESC;

-- CANCELLATION & RELIABILITY ANALYSIS
-- Overall cancellation rate
SELECT
    COUNT(*) FILTER (WHERE ride_status = 'cancelled') * 100.0 / COUNT(*) AS cancellation_rate
FROM rides_fact;

-- Cancellation rate by service
SELECT
    s.service_name,
    COUNT(*) FILTER (WHERE r.ride_status = 'cancelled') * 100.0 / COUNT(*) AS cancellation_rate
FROM rides_fact r
JOIN services_dim s ON r.service_id = s.service_id
GROUP BY s.service_name;

-- Payment-method-wise cancellation rate
SELECT
    payment_method,
    COUNT(*) FILTER (WHERE ride_status = 'cancelled') * 100.0 / COUNT(*) AS cancellation_rate
FROM rides_fact
GROUP BY payment_method
ORDER BY cancellation_rate DESC;

-- CONGESTION & PRODUCTIVITY ANALYTICS
-- Most congested pickup zones
SELECT
    l.location_name,
    AVG(r.duration_minutes / NULLIF(r.distance_km,0)) AS congestion_score
FROM rides_fact r
JOIN locations_dim l ON r.source_id = l.location_id
WHERE r.ride_status = 'completed'
GROUP BY l.location_name
ORDER BY congestion_score DESC
LIMIT 10;

-- Congestion impact by hour
SELECT
    hour_of_day,
    AVG(congestion_score) AS avg_congestion
FROM congestion_index
GROUP BY hour_of_day
ORDER BY hour_of_day;

-- Revenue per minute under congestion
SELECT
    AVG(f.total_fare / NULLIF(r.duration_minutes,0)) AS revenue_per_minute
FROM rides_fact r
JOIN fare_fact f ON r.ride_id = f.ride_id
WHERE r.ride_status = 'completed';

-- ROUTE & LOCATION PERFORMANCE
-- Top 10 highest-revenue routes
SELECT
    src.location_name AS source,
    dest.location_name AS destination,
    SUM(f.total_fare) AS route_revenue
FROM rides_fact r
JOIN fare_fact f ON r.ride_id = f.ride_id
JOIN locations_dim src ON r.source_id = src.location_id
JOIN locations_dim dest ON r.destination_id = dest.location_id
WHERE r.ride_status = 'completed'
GROUP BY source, destination
ORDER BY route_revenue DESC
LIMIT 10;

-- Least efficient routes (low fare per km)
SELECT
    src.location_name AS source,
    dest.location_name AS destination,
    AVG(f.total_fare / NULLIF(r.distance_km,0)) AS fare_per_km
FROM rides_fact r
JOIN fare_fact f ON r.ride_id = f.ride_id
JOIN locations_dim src ON r.source_id = src.location_id
JOIN locations_dim dest ON r.destination_id = dest.location_id
WHERE r.ride_status = 'completed'
GROUP BY source, destination
ORDER BY fare_per_km
LIMIT 10;

-- ADVANCED WINDOW FUNCTION ANALYSIS
-- Rank routes by revenue within each service (Top 5 per service)
WITH ranked_routes AS (
    SELECT
        s.service_name,
        src.location_name AS source,
        dest.location_name AS destination,
        SUM(f.total_fare) AS total_revenue,
        RANK() OVER (
            PARTITION BY s.service_name
            ORDER BY SUM(f.total_fare) DESC
        ) AS revenue_rank
    FROM rides_fact r
    JOIN fare_fact f ON r.ride_id = f.ride_id
    JOIN services_dim s ON r.service_id = s.service_id
    JOIN locations_dim src ON r.source_id = src.location_id
    JOIN locations_dim dest ON r.destination_id = dest.location_id
    WHERE r.ride_status = 'completed'
    GROUP BY s.service_name, source, destination
)
SELECT *
FROM ranked_routes
WHERE revenue_rank <= 5
ORDER BY service_name, revenue_rank;