# Athena Query Examples

This document provides example queries you can run in AWS Athena to analyze your application logs.

## Prerequisites

Before running queries, ensure:
1. Glue crawler has run successfully
2. Table `app_logs` exists in database `app_logs_db`
3. Query result location is configured in Athena settings

## Quick Start Queries

### 1. View Recent Logs
```sql
SELECT *
FROM app_logs
ORDER BY timestamp DESC
LIMIT 100;
```

### 2. Count Total Logs
```sql
SELECT COUNT(*) as total_logs
FROM app_logs;
```

### 3. Check Log Levels Distribution
```sql
SELECT 
    level,
    COUNT(*) as count
FROM app_logs
GROUP BY level
ORDER BY count DESC;
```

## Error Analysis Examples

### Find All Errors Today
```sql
SELECT 
    timestamp,
    user_id,
    action,
    error_code,
    error_message
FROM app_logs
WHERE level = 'ERROR'
    AND date_format(date_parse(timestamp, '%Y-%m-%dT%H:%i:%sZ'), '%Y-%m-%d') = 
        date_format(current_timestamp, '%Y-%m-%d')
ORDER BY timestamp DESC;
```

### Error Rate Over Time
```sql
SELECT 
    date_format(date_parse(timestamp, '%Y-%m-%dT%H:%i:%sZ'), '%Y-%m-%d %H:00') as hour,
    COUNT(*) as total,
    SUM(CASE WHEN level = 'ERROR' THEN 1 ELSE 0 END) as errors,
    ROUND(SUM(CASE WHEN level = 'ERROR' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as error_rate
FROM app_logs
WHERE timestamp >= current_timestamp - interval '24' hour
GROUP BY date_format(date_parse(timestamp, '%Y-%m-%dT%H:%i:%sZ'), '%Y-%m-%d %H:00')
ORDER BY hour DESC;
```

## User Activity Examples

### Most Active Users
```sql
SELECT 
    user_id,
    COUNT(*) as action_count,
    COUNT(DISTINCT session_id) as session_count
FROM app_logs
WHERE timestamp >= current_timestamp - interval '7' day
GROUP BY user_id
ORDER BY action_count DESC
LIMIT 20;
```

### User Login Activity
```sql
SELECT 
    date_format(date_parse(timestamp, '%Y-%m-%dT%H:%i:%sZ'), '%Y-%m-%d') as date,
    COUNT(DISTINCT user_id) as unique_logins
FROM app_logs
WHERE action = 'login'
    AND status = 'success'
GROUP BY date_format(date_parse(timestamp, '%Y-%m-%dT%H:%i:%sZ'), '%Y-%m-%d')
ORDER BY date DESC;
```

## Performance Examples

### Average Response Time by Action
```sql
SELECT 
    action,
    COUNT(*) as requests,
    AVG(response_time_ms) as avg_ms,
    APPROX_PERCENTILE(response_time_ms, 0.95) as p95_ms
FROM app_logs
WHERE response_time_ms IS NOT NULL
GROUP BY action
ORDER BY avg_ms DESC;
```

### Slow Requests
```sql
SELECT 
    timestamp,
    user_id,
    action,
    endpoint,
    response_time_ms
FROM app_logs
WHERE response_time_ms > 2000
ORDER BY response_time_ms DESC
LIMIT 50;
```

## Advanced Examples

### User Journey Analysis
```sql
SELECT 
    user_id,
    session_id,
    action,
    timestamp,
    LAG(action) OVER (PARTITION BY session_id ORDER BY timestamp) as previous_action
FROM app_logs
WHERE user_id = 'user123'
ORDER BY session_id, timestamp;
```

### Error Patterns by User
```sql
SELECT 
    user_id,
    COUNT(*) as total_errors,
    COUNT(DISTINCT error_code) as unique_error_codes,
    COLLECT_SET(error_message) as error_messages
FROM app_logs
WHERE level = 'ERROR'
GROUP BY user_id
HAVING COUNT(*) > 5
ORDER BY total_errors DESC;
```

## Tips for Better Performance

1. **Use Partitioning**: If your table is partitioned, always include partition filters:
   ```sql
   WHERE year = '2024' AND month = '01' AND day = '01'
   ```

2. **Limit Results**: Always use LIMIT when exploring data:
   ```sql
   SELECT * FROM app_logs LIMIT 100;
   ```

3. **Use Approximate Functions**: For large datasets, use `APPROX_PERCENTILE` instead of exact percentiles

4. **Filter Early**: Apply WHERE clauses before GROUP BY to reduce data scanned

5. **Use Columnar Formats**: Consider converting logs to Parquet format for better performance

## Saving Queries

You can save frequently used queries in Athena:
1. Run your query
2. Click "Save as" 
3. Give it a name and optional description
4. Access saved queries from the "Saved queries" tab

## Scheduling Queries

To schedule queries:
1. Use AWS EventBridge to trigger Lambda functions
2. Lambda can execute Athena queries via SDK
3. Store results in S3 or send to CloudWatch

Example Lambda function structure:
```python
import boto3

athena = boto3.client('athena')

def lambda_handler(event, context):
    response = athena.start_query_execution(
        QueryString='SELECT COUNT(*) FROM app_logs',
        QueryExecutionContext={'Database': 'app_logs_db'},
        ResultConfiguration={'OutputLocation': 's3://your-bucket/results/'}
    )
    return response
```

