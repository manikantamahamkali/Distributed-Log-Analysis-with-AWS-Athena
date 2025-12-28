#!/bin/bash

# Setup AWS Glue Crawler for Application Logs
# Replace placeholders with your actual values

BUCKET_NAME="your-bucket-name"
CRAWLER_NAME="app-logs-crawler"
DATABASE_NAME="app_logs_db"
ROLE_ARN="arn:aws:iam::YOUR_ACCOUNT_ID:role/AWSGlueServiceRole"
REGION="us-east-1"

echo "Setting up AWS Glue Crawler..."

# Create Glue Database
echo "Creating Glue database: $DATABASE_NAME"
aws glue create-database \
    --database-input "Name=$DATABASE_NAME,Description=Database for application logs" \
    --region $REGION

# Create JSON classifier for logs
echo "Creating JSON classifier..."
aws glue create-classifier \
    --json-classifier "Name=json-classifier,JsonPath=\$[*]" \
    --region $REGION || echo "Classifier may already exist"

# Create crawler using the configuration file
echo "Creating crawler: $CRAWLER_NAME"
aws glue create-crawler \
    --name $CRAWLER_NAME \
    --role $ROLE_ARN \
    --database-name $DATABASE_NAME \
    --description "Crawler for application logs stored in S3" \
    --targets "S3Targets=[{Path=s3://$BUCKET_NAME/app-logs/}]" \
    --schema-change-policy "UpdateBehavior=UPDATE_IN_DATABASE,DeleteBehavior=LOG" \
    --recrawl-policy "RecrawlBehavior=CRAWL_EVERYTHING" \
    --region $REGION

# Schedule crawler to run daily (optional)
echo "Scheduling crawler to run daily..."
aws glue put-crawler-schedule \
    --crawler-name $CRAWLER_NAME \
    --schedule-expression "cron(0 2 * * ? *)" \
    --region $REGION || echo "Schedule update skipped"

# Start the crawler
echo "Starting crawler..."
aws glue start-crawler --name $CRAWLER_NAME --region $REGION

echo "Waiting for crawler to complete..."
# Wait for crawler to finish (check status)
aws glue get-crawler --name $CRAWLER_NAME --region $REGION --query 'Crawler.State' --output text

echo "Glue Crawler setup complete!"
echo "Crawler Name: $CRAWLER_NAME"
echo "Database: $DATABASE_NAME"
echo "Check the AWS Glue console for crawler status and table creation."

