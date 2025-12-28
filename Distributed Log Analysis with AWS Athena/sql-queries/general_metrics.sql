-- General Metrics and Dashboard Queries
-- This query provides high-level metrics for monitoring dashboards

-- Overall System Health Summary
SELECT 
    COUNT(*) as total_logs,
    COUNT(DISTINCT user_id) as unique_users,
    COUNT(DISTINCT session_id) as unique_sessions,
    SUM(CASE WHEN level = 'INFO' THEN 1 ELSE 0 END) as info_logs,
    SUM(CASE WHEN level = 'WARN' THEN 1 ELSE 0 END) as warning_logs,
    SUM(CASE WHEN level = 'ERROR' THEN 1 ELSE 0 END) as error_logs,
    ROUND(SUM(CASE WHEN level = 'ERROR' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as error_rate_percent,
    AVG(response_time_ms) as avg_response_time_ms
FROM app_logs
WHERE timestamp >= current_timestamp - interval '24' hour;

-- Log Level Distribution
SELECT 
    level,
    COUNT(*) as count,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2) as percentage
FROM app_logs
WHERE timestamp >= current_timestamp - interval '7' day
GROUP BY level
ORDER BY count DESC;

-- Action Type Distribution
SELECT 
    action,
    COUNT(*) as count,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2) as percentage,
    AVG(response_time_ms) as avg_response_time_ms
FROM app_logs
WHERE timestamp >= current_timestamp - interval '7' day
GROUP BY action
ORDER BY count DESC;

-- Status Distribution
SELECT 
    status,
    COUNT(*) as count,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2) as percentage
FROM app_logs
WHERE status IS NOT NULL
    AND timestamp >= current_timestamp - interval '7' day
GROUP BY status
ORDER BY count DESC;

-- User Agent Distribution
SELECT 
    user_agent,
    COUNT(*) as count,
    COUNT(DISTINCT user_id) as unique_users,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2) as percentage
FROM app_logs
WHERE user_agent IS NOT NULL
    AND timestamp >= current_timestamp - interval '7' day
GROUP BY user_agent
ORDER BY count DESC;

-- Recent Activity Timeline
SELECT 
    date_format(date_parse(timestamp, '%Y-%m-%dT%H:%i:%sZ'), '%Y-%m-%d %H:00') as hour,
    COUNT(*) as log_count,
    COUNT(DISTINCT user_id) as active_users,
    SUM(CASE WHEN level = 'ERROR' THEN 1 ELSE 0 END) as errors
FROM app_logs
WHERE timestamp >= current_timestamp - interval '24' hour
GROUP BY date_format(date_parse(timestamp, '%Y-%m-%dT%H:%i:%sZ'), '%Y-%m-%d %H:00')
ORDER BY hour DESC;

-- Top Pages by Views
SELECT 
    page,
    COUNT(*) as views,
    COUNT(DISTINCT user_id) as unique_visitors,
    AVG(response_time_ms) as avg_load_time_ms
FROM app_logs
WHERE action = 'view_page'
    AND page IS NOT NULL
    AND timestamp >= current_timestamp - interval '7' day
GROUP BY page
ORDER BY views DESC
LIMIT 20;

-- API Endpoint Usage
SELECT 
    endpoint,
    COUNT(*) as request_count,
    COUNT(DISTINCT user_id) as unique_users,
    SUM(CASE WHEN level = 'ERROR' THEN 1 ELSE 0 END) as error_count,
    AVG(response_time_ms) as avg_response_time_ms
FROM app_logs
WHERE endpoint IS NOT NULL
    AND timestamp >= current_timestamp - interval '7' day
GROUP BY endpoint
ORDER BY request_count DESC
LIMIT 20;

-- Geographic/IP Analysis (simplified)
SELECT 
    SUBSTRING(ip_address, 1, 7) as ip_prefix,
    COUNT(*) as request_count,
    COUNT(DISTINCT user_id) as unique_users,
    SUM(CASE WHEN level = 'ERROR' THEN 1 ELSE 0 END) as error_count
FROM app_logs
WHERE timestamp >= current_timestamp - interval '7' day
GROUP BY SUBSTRING(ip_address, 1, 7)
ORDER BY request_count DESC
LIMIT 20;

