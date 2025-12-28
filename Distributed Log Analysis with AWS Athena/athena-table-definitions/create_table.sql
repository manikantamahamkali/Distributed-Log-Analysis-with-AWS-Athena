-- Athena Table Definition for Application Logs
-- This table definition can be used if you prefer manual table creation over Glue Crawler

CREATE EXTERNAL TABLE IF NOT EXISTS app_logs (
    timestamp string,
    level string,
    user_id string,
    session_id string,
    action string,
    status string,
    ip_address string,
    response_time_ms int,
    page string,
    endpoint string,
    error_code string,
    error_message string,
    user_agent string,
    product_id string
)
PARTITIONED BY (
    year string,
    month string,
    day string
)
ROW FORMAT SERDE 'org.openx.data.jsonserde.JsonSerDe'
WITH SERDEPROPERTIES (
    'ignore.malformed.json' = 'true',
    'mapping.timestamp' = 'timestamp',
    'mapping.level' = 'level',
    'mapping.user_id' = 'user_id',
    'mapping.session_id' = 'session_id',
    'mapping.action' = 'action',
    'mapping.status' = 'status',
    'mapping.ip_address' = 'ip_address',
    'mapping.response_time_ms' = 'response_time_ms',
    'mapping.page' = 'page',
    'mapping.endpoint' = 'endpoint',
    'mapping.error_code' = 'error_code',
    'mapping.error_message' = 'error_message',
    'mapping.user_agent' = 'user_agent',
    'mapping.product_id' = 'product_id'
)
STORED AS INPUTFORMAT 'org.apache.hadoop.mapred.TextInputFormat'
OUTPUTFORMAT 'org.apache.hadoop.hive.ql.io.HiveIgnoreKeyTextOutputFormat'
LOCATION 's3://your-bucket-name/app-logs/'
TBLPROPERTIES (
    'projection.enabled' = 'true',
    'projection.year.type' = 'integer',
    'projection.year.range' = '2024,2025',
    'projection.year.format' = 'yyyy',
    'projection.year.interval' = '1',
    'projection.month.type' = 'integer',
    'projection.month.range' = '1,12',
    'projection.month.format' = 'MM',
    'projection.month.interval' = '1',
    'projection.day.type' = 'integer',
    'projection.day.range' = '1,31',
    'projection.day.format' = 'dd',
    'projection.day.interval' = '1',
    'storage.location.template' = 's3://your-bucket-name/app-logs/year=${year}/month=${month}/day=${day}/'
);

-- Alternative simpler table definition without partitioning
CREATE EXTERNAL TABLE IF NOT EXISTS app_logs_simple (
    timestamp string,
    level string,
    user_id string,
    session_id string,
    action string,
    status string,
    ip_address string,
    response_time_ms int,
    page string,
    endpoint string,
    error_code string,
    error_message string,
    user_agent string,
    product_id string
)
ROW FORMAT SERDE 'org.openx.data.jsonserde.JsonSerDe'
WITH SERDEPROPERTIES (
    'ignore.malformed.json' = 'true'
)
STORED AS INPUTFORMAT 'org.apache.hadoop.mapred.TextInputFormat'
OUTPUTFORMAT 'org.apache.hadoop.hive.ql.io.HiveIgnoreKeyTextOutputFormat'
LOCATION 's3://your-bucket-name/app-logs/'
TBLPROPERTIES ('has_encrypted_data'='false');

