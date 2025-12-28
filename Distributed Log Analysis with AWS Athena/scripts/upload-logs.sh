#!/bin/bash

# Script to upload log files to S3
# Usage: ./upload-logs.sh [bucket-name] [date-prefix]

BUCKET_NAME="${1:-your-bucket-name}"
DATE_PREFIX="${2:-$(date +%Y/%m/%d)}"

echo "Uploading logs to s3://$BUCKET_NAME/app-logs/$DATE_PREFIX/"

# Upload sample logs with date-based partitioning
aws s3 cp ../sample-logs/app_logs_2024_01_01.json \
    s3://$BUCKET_NAME/app-logs/year=2024/month=01/day=01/app_logs_2024_01_01.json

aws s3 cp ../sample-logs/app_logs_2024_01_02.json \
    s3://$BUCKET_NAME/app-logs/year=2024/month=01/day=02/app_logs_2024_01_02.json

aws s3 cp ../sample-logs/app_logs_2024_01_03.json \
    s3://$BUCKET_NAME/app-logs/year=2024/month=01/day=03/app_logs_2024_01_03.json

echo "Logs uploaded successfully!"
echo "To query in Athena, run the crawler or use the table definition in athena-table-definitions/"

