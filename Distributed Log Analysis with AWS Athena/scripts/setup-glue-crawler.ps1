# PowerShell script to setup AWS Glue Crawler for Application Logs
# Replace placeholders with your actual values

$BUCKET_NAME = "your-bucket-name"
$CRAWLER_NAME = "app-logs-crawler"
$DATABASE_NAME = "app_logs_db"
$ROLE_ARN = "arn:aws:iam::YOUR_ACCOUNT_ID:role/AWSGlueServiceRole"
$REGION = "us-east-1"

Write-Host "Setting up AWS Glue Crawler..."

# Create Glue Database
Write-Host "Creating Glue database: $DATABASE_NAME"
aws glue create-database `
    --database-input "Name=$DATABASE_NAME,Description=Database for application logs" `
    --region $REGION

# Create JSON classifier for logs
Write-Host "Creating JSON classifier..."
aws glue create-classifier `
    --json-classifier "Name=json-classifier,JsonPath=`$[*]" `
    --region $REGION 2>$null
if ($LASTEXITCODE -ne 0) {
    Write-Host "Classifier may already exist, continuing..."
}

# Create crawler
Write-Host "Creating crawler: $CRAWLER_NAME"
aws glue create-crawler `
    --name $CRAWLER_NAME `
    --role $ROLE_ARN `
    --database-name $DATABASE_NAME `
    --description "Crawler for application logs stored in S3" `
    --targets "S3Targets=[{Path=s3://$BUCKET_NAME/app-logs/}]" `
    --schema-change-policy "UpdateBehavior=UPDATE_IN_DATABASE,DeleteBehavior=LOG" `
    --recrawl-policy "RecrawlBehavior=CRAWL_EVERYTHING" `
    --region $REGION

# Schedule crawler to run daily (optional)
Write-Host "Scheduling crawler to run daily..."
aws glue put-crawler-schedule `
    --crawler-name $CRAWLER_NAME `
    --schedule-expression "cron(0 2 * * ? *)" `
    --region $REGION 2>$null
if ($LASTEXITCODE -ne 0) {
    Write-Host "Schedule update skipped"
}

# Start the crawler
Write-Host "Starting crawler..."
aws glue start-crawler --name $CRAWLER_NAME --region $REGION

Write-Host "Waiting for crawler to complete..."
Start-Sleep -Seconds 5

# Check crawler status
$state = aws glue get-crawler --name $CRAWLER_NAME --region $REGION --query 'Crawler.State' --output text
Write-Host "Crawler State: $state"

Write-Host "Glue Crawler setup complete!"
Write-Host "Crawler Name: $CRAWLER_NAME"
Write-Host "Database: $DATABASE_NAME"
Write-Host "Check the AWS Glue console for crawler status and table creation."

