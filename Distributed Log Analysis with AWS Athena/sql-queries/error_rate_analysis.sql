-- Error Rate Analysis Query
-- This query calculates error rates by hour, day, and overall

-- Overall Error Rate
SELECT 
    COUNT(*) as total_logs,
    SUM(CASE WHEN level = 'ERROR' THEN 1 ELSE 0 END) as error_count,
    ROUND(SUM(CASE WHEN level = 'ERROR' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as error_rate_percent
FROM app_logs
WHERE timestamp >= current_timestamp - interval '7' day;

-- Error Rate by Hour
SELECT 
    date_format(date_parse(timestamp, '%Y-%m-%dT%H:%i:%sZ'), '%Y-%m-%d %H:00') as hour,
    COUNT(*) as total_logs,
    SUM(CASE WHEN level = 'ERROR' THEN 1 ELSE 0 END) as error_count,
    ROUND(SUM(CASE WHEN level = 'ERROR' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as error_rate_percent
FROM app_logs
WHERE timestamp >= current_timestamp - interval '7' day
GROUP BY date_format(date_parse(timestamp, '%Y-%m-%dT%H:%i:%sZ'), '%Y-%m-%d %H:00')
ORDER BY hour DESC;

-- Error Rate by Day
SELECT 
    date_format(date_parse(timestamp, '%Y-%m-%dT%H:%i:%sZ'), '%Y-%m-%d') as date,
    COUNT(*) as total_logs,
    SUM(CASE WHEN level = 'ERROR' THEN 1 ELSE 0 END) as error_count,
    ROUND(SUM(CASE WHEN level = 'ERROR' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as error_rate_percent
FROM app_logs
WHERE timestamp >= current_timestamp - interval '30' day
GROUP BY date_format(date_parse(timestamp, '%Y-%m-%dT%H:%i:%sZ'), '%Y-%m-%d')
ORDER BY date DESC;

-- Error Rate by Error Code
SELECT 
    error_code,
    COUNT(*) as error_count,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2) as percentage_of_errors
FROM app_logs
WHERE level = 'ERROR' 
    AND error_code IS NOT NULL
    AND timestamp >= current_timestamp - interval '7' day
GROUP BY error_code
ORDER BY error_count DESC;

-- Error Rate by Endpoint
SELECT 
    endpoint,
    COUNT(*) as total_requests,
    SUM(CASE WHEN level = 'ERROR' THEN 1 ELSE 0 END) as error_count,
    ROUND(SUM(CASE WHEN level = 'ERROR' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as error_rate_percent,
    AVG(response_time_ms) as avg_response_time_ms
FROM app_logs
WHERE endpoint IS NOT NULL
    AND timestamp >= current_timestamp - interval '7' day
GROUP BY endpoint
ORDER BY error_rate_percent DESC;

-- Top Error Messages
SELECT 
    error_message,
    error_code,
    COUNT(*) as occurrence_count
FROM app_logs
WHERE level = 'ERROR' 
    AND error_message IS NOT NULL
    AND timestamp >= current_timestamp - interval '7' day
GROUP BY error_message, error_code
ORDER BY occurrence_count DESC
LIMIT 20;

