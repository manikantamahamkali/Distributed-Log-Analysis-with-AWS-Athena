-- Performance Metrics Analysis Query
-- This query analyzes response times, throughput, and performance patterns

-- Overall Performance Metrics
SELECT 
    COUNT(*) as total_requests,
    AVG(response_time_ms) as avg_response_time_ms,
    MIN(response_time_ms) as min_response_time_ms,
    MAX(response_time_ms) as max_response_time_ms,
    APPROX_PERCENTILE(response_time_ms, 0.5) as median_response_time_ms,
    APPROX_PERCENTILE(response_time_ms, 0.95) as p95_response_time_ms,
    APPROX_PERCENTILE(response_time_ms, 0.99) as p99_response_time_ms
FROM app_logs
WHERE response_time_ms IS NOT NULL
    AND timestamp >= current_timestamp - interval '7' day;

-- Performance by Action Type
SELECT 
    action,
    COUNT(*) as request_count,
    AVG(response_time_ms) as avg_response_time_ms,
    APPROX_PERCENTILE(response_time_ms, 0.95) as p95_response_time_ms,
    APPROX_PERCENTILE(response_time_ms, 0.99) as p99_response_time_ms,
    SUM(CASE WHEN response_time_ms > 1000 THEN 1 ELSE 0 END) as slow_requests_count
FROM app_logs
WHERE response_time_ms IS NOT NULL
    AND timestamp >= current_timestamp - interval '7' day
GROUP BY action
ORDER BY avg_response_time_ms DESC;

-- Performance by Endpoint
SELECT 
    endpoint,
    COUNT(*) as request_count,
    AVG(response_time_ms) as avg_response_time_ms,
    APPROX_PERCENTILE(response_time_ms, 0.95) as p95_response_time_ms,
    APPROX_PERCENTILE(response_time_ms, 0.99) as p99_response_time_ms,
    SUM(CASE WHEN response_time_ms > 2000 THEN 1 ELSE 0 END) as very_slow_requests
FROM app_logs
WHERE endpoint IS NOT NULL
    AND response_time_ms IS NOT NULL
    AND timestamp >= current_timestamp - interval '7' day
GROUP BY endpoint
ORDER BY avg_response_time_ms DESC;

-- Performance Trends by Hour
SELECT 
    date_format(date_parse(timestamp, '%Y-%m-%dT%H:%i:%sZ'), '%Y-%m-%d %H:00') as hour,
    COUNT(*) as request_count,
    AVG(response_time_ms) as avg_response_time_ms,
    APPROX_PERCENTILE(response_time_ms, 0.95) as p95_response_time_ms
FROM app_logs
WHERE response_time_ms IS NOT NULL
    AND timestamp >= current_timestamp - interval '7' day
GROUP BY date_format(date_parse(timestamp, '%Y-%m-%dT%H:%i:%sZ'), '%Y-%m-%d %H:00')
ORDER BY hour DESC;

-- Slow Requests Analysis
SELECT 
    timestamp,
    user_id,
    action,
    endpoint,
    response_time_ms,
    status,
    error_message
FROM app_logs
WHERE response_time_ms > 2000
    AND timestamp >= current_timestamp - interval '7' day
ORDER BY response_time_ms DESC
LIMIT 100;

-- Performance by Status Code
SELECT 
    CASE 
        WHEN level = 'ERROR' THEN 'Error'
        WHEN status = 'failed' THEN 'Failed'
        WHEN status = 'success' THEN 'Success'
        ELSE 'Other'
    END as status_category,
    COUNT(*) as request_count,
    AVG(response_time_ms) as avg_response_time_ms,
    APPROX_PERCENTILE(response_time_ms, 0.95) as p95_response_time_ms
FROM app_logs
WHERE response_time_ms IS NOT NULL
    AND timestamp >= current_timestamp - interval '7' day
GROUP BY 
    CASE 
        WHEN level = 'ERROR' THEN 'Error'
        WHEN status = 'failed' THEN 'Failed'
        WHEN status = 'success' THEN 'Success'
        ELSE 'Other'
    END
ORDER BY avg_response_time_ms DESC;

-- Throughput Analysis (Requests per Minute)
SELECT 
    date_format(date_parse(timestamp, '%Y-%m-%dT%H:%i:%sZ'), '%Y-%m-%d %H:%i') as minute,
    COUNT(*) as requests_per_minute
FROM app_logs
WHERE timestamp >= current_timestamp - interval '24' hour
GROUP BY date_format(date_parse(timestamp, '%Y-%m-%dT%H:%i:%sZ'), '%Y-%m-%d %H:%i')
ORDER BY minute DESC;

-- Performance by IP Address (identify potential issues)
SELECT 
    ip_address,
    COUNT(*) as request_count,
    AVG(response_time_ms) as avg_response_time_ms,
    SUM(CASE WHEN level = 'ERROR' THEN 1 ELSE 0 END) as error_count
FROM app_logs
WHERE timestamp >= current_timestamp - interval '7' day
GROUP BY ip_address
HAVING COUNT(*) > 10
ORDER BY avg_response_time_ms DESC;

