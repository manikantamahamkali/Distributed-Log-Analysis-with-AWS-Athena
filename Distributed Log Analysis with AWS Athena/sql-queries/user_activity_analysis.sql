-- User Activity Analysis Query
-- This query analyzes user activity patterns, sessions, and engagement metrics

-- Daily Active Users (DAU)
SELECT 
    date_format(date_parse(timestamp, '%Y-%m-%dT%H:%i:%sZ'), '%Y-%m-%d') as date,
    COUNT(DISTINCT user_id) as daily_active_users
FROM app_logs
WHERE timestamp >= current_timestamp - interval '30' day
GROUP BY date_format(date_parse(timestamp, '%Y-%m-%dT%H:%i:%sZ'), '%Y-%m-%d')
ORDER BY date DESC;

-- Most Active Users
SELECT 
    user_id,
    COUNT(*) as total_actions,
    COUNT(DISTINCT session_id) as total_sessions,
    COUNT(DISTINCT date_format(date_parse(timestamp, '%Y-%m-%dT%H:%i:%sZ'), '%Y-%m-%d')) as active_days,
    MIN(timestamp) as first_seen,
    MAX(timestamp) as last_seen
FROM app_logs
WHERE timestamp >= current_timestamp - interval '30' day
GROUP BY user_id
ORDER BY total_actions DESC
LIMIT 50;

-- User Actions Breakdown
SELECT 
    user_id,
    action,
    COUNT(*) as action_count,
    AVG(response_time_ms) as avg_response_time_ms,
    SUM(CASE WHEN status = 'success' THEN 1 ELSE 0 END) as success_count,
    SUM(CASE WHEN status = 'error' OR status = 'failed' THEN 1 ELSE 0 END) as failure_count
FROM app_logs
WHERE timestamp >= current_timestamp - interval '7' day
GROUP BY user_id, action
ORDER BY user_id, action_count DESC;

-- Session Analysis
SELECT 
    session_id,
    user_id,
    MIN(timestamp) as session_start,
    MAX(timestamp) as session_end,
    COUNT(*) as actions_in_session,
    COUNT(DISTINCT action) as unique_actions,
    SUM(CASE WHEN action = 'login' THEN 1 ELSE 0 END) as login_count,
    SUM(CASE WHEN action = 'logout' THEN 1 ELSE 0 END) as logout_count,
    AVG(response_time_ms) as avg_response_time_ms
FROM app_logs
WHERE timestamp >= current_timestamp - interval '7' day
GROUP BY session_id, user_id
ORDER BY actions_in_session DESC
LIMIT 100;

-- Average Session Duration (estimated from first to last action)
SELECT 
    user_id,
    COUNT(DISTINCT session_id) as total_sessions,
    AVG(
        CAST(
            date_diff('minute', 
                date_parse(MIN(timestamp), '%Y-%m-%dT%H:%i:%sZ'),
                date_parse(MAX(timestamp), '%Y-%m-%dT%H:%i:%sZ')
            ) AS DOUBLE
        )
    ) as avg_session_duration_minutes
FROM app_logs
WHERE timestamp >= current_timestamp - interval '7' day
GROUP BY user_id, session_id
HAVING COUNT(*) > 1;

-- Page Views Analysis
SELECT 
    page,
    COUNT(*) as page_views,
    COUNT(DISTINCT user_id) as unique_visitors,
    AVG(response_time_ms) as avg_load_time_ms
FROM app_logs
WHERE action = 'view_page'
    AND page IS NOT NULL
    AND timestamp >= current_timestamp - interval '7' day
GROUP BY page
ORDER BY page_views DESC;

-- User Activity by Hour of Day
SELECT 
    date_format(date_parse(timestamp, '%Y-%m-%dT%H:%i:%sZ'), '%H:00') as hour_of_day,
    COUNT(*) as total_actions,
    COUNT(DISTINCT user_id) as active_users
FROM app_logs
WHERE timestamp >= current_timestamp - interval '7' day
GROUP BY date_format(date_parse(timestamp, '%Y-%m-%dT%H:%i:%sZ'), '%H:00')
ORDER BY hour_of_day;

-- User Retention (users who logged in multiple days)
SELECT 
    user_id,
    COUNT(DISTINCT date_format(date_parse(timestamp, '%Y-%m-%dT%H:%i:%sZ'), '%Y-%m-%d')) as days_active,
    MIN(date_format(date_parse(timestamp, '%Y-%m-%dT%H:%i:%sZ'), '%Y-%m-%d')) as first_active_date,
    MAX(date_format(date_parse(timestamp, '%Y-%m-%dT%H:%i:%sZ'), '%Y-%m-%d')) as last_active_date
FROM app_logs
WHERE action = 'login'
    AND status = 'success'
    AND timestamp >= current_timestamp - interval '30' day
GROUP BY user_id
HAVING COUNT(DISTINCT date_format(date_parse(timestamp, '%Y-%m-%dT%H:%i:%sZ'), '%Y-%m-%d')) > 1
ORDER BY days_active DESC;

