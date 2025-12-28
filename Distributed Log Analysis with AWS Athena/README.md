# Distributed Log Analysis with AWS Athena

This project demonstrates how to set up a distributed log analysis system using AWS S3, AWS Athena, and AWS Glue to analyze application logs stored in JSON format.

## Architecture Overview

```
Application Logs (JSON) 
    ↓
AWS S3 Bucket (Storage)
    ↓
AWS Glue Crawler (Schema Discovery)
    ↓
AWS Glue Data Catalog (Metadata)
    ↓
AWS Athena (SQL Queries)
    ↓
Analysis Results & Metrics
```

## Project Structure

```
.
├── sample-logs/                    # Sample JSON log files
│   ├── app_logs_2024_01_01.json
│   ├── app_logs_2024_01_02.json
│   └── app_logs_2024_01_03.json
├── athena-table-definitions/       # Athena DDL statements
│   └── create_table.sql
├── sql-queries/                    # SQL analysis queries
│   ├── error_rate_analysis.sql
│   ├── user_activity_analysis.sql
│   ├── performance_metrics.sql
│   └── general_metrics.sql
├── glue-crawler/                   # Glue crawler configuration
│   └── crawler-config.json
├── scripts/                        # Setup and utility scripts
│   ├── setup-s3-bucket.sh
│   ├── setup-glue-crawler.sh
│   ├── upload-logs.sh
│   └── run-athena-queries.sh
└── README.md                       # This file
```

## Prerequisites

1. **AWS Account** with appropriate permissions
2. **AWS CLI** installed and configured
   ```bash
   aws configure
   ```
3. **IAM Permissions** for:
   - S3 (create bucket, upload files, read)
   - Glue (create database, crawler, run crawler)
   - Athena (create/run queries, access results)
   - IAM (create/attach policies for Glue service role)

## Setup Instructions

### Step 1: Create S3 Bucket

1. **Update the bucket name** in `scripts/setup-s3-bucket.sh`:
   ```bash
   BUCKET_NAME="your-unique-bucket-name"
   REGION="us-east-1"
   ```

2. **Run the setup script**:
   ```bash
   cd scripts
   chmod +x setup-s3-bucket.sh
   ./setup-s3-bucket.sh
   ```

   Or manually create the bucket:
   ```bash
   aws s3 mb s3://your-bucket-name --region us-east-1
   aws s3 cp ../sample-logs/ s3://your-bucket-name/app-logs/ --recursive
   ```

### Step 2: Set Up IAM Role for Glue

1. **Create IAM Role** for AWS Glue:
   - Go to IAM Console → Roles → Create Role
   - Select "AWS Glue" as the service
   - Attach policies:
     - `AWSGlueServiceRole`
     - Custom policy for S3 access:
       ```json
       {
         "Version": "2012-10-17",
         "Statement": [
           {
             "Effect": "Allow",
             "Action": [
               "s3:GetObject",
               "s3:PutObject"
             ],
             "Resource": "arn:aws:s3:::your-bucket-name/*"
           },
           {
             "Effect": "Allow",
             "Action": [
               "s3:ListBucket"
             ],
             "Resource": "arn:aws:s3:::your-bucket-name"
           }
         ]
       }
       ```
   - Note the Role ARN (e.g., `arn:aws:iam::123456789012:role/AWSGlueServiceRole`)

2. **Update the role ARN** in `scripts/setup-glue-crawler.sh`:
   ```bash
   ROLE_ARN="arn:aws:iam::YOUR_ACCOUNT_ID:role/AWSGlueServiceRole"
   ```

### Step 3: Create Glue Database and Crawler

1. **Update configuration** in `scripts/setup-glue-crawler.sh`:
   ```bash
   BUCKET_NAME="your-bucket-name"
   DATABASE_NAME="app_logs_db"
   ROLE_ARN="arn:aws:iam::YOUR_ACCOUNT_ID:role/AWSGlueServiceRole"
   ```

2. **Run the setup script**:
   ```bash
   chmod +x setup-glue-crawler.sh
   ./setup-glue-crawler.sh
   ```

   Or manually create via AWS Console:
   - Go to AWS Glue Console
   - Create Database: `app_logs_db`
   - Create Crawler: `app-logs-crawler`
     - Data source: S3 path `s3://your-bucket-name/app-logs/`
     - IAM Role: Select the role created in Step 2
     - Output: Database `app_logs_db`
   - Run the crawler

### Step 4: Verify Table Creation

1. **Check Glue Data Catalog**:
   - Go to AWS Glue Console → Tables
   - Verify table `app_logs` was created
   - Review the schema (should match JSON structure)

2. **Or use AWS CLI**:
   ```bash
   aws glue get-table --database-name app_logs_db --name app_logs
   ```

### Step 5: Query Data in Athena

1. **Set up Athena**:
   - Go to AWS Athena Console
   - Set up query result location in S3 (if not already done)
   - Select database: `app_logs_db`

2. **Run sample queries**:
   - Open `sql-queries/error_rate_analysis.sql`
   - Copy queries to Athena Query Editor
   - Execute and view results

3. **Or use the script** (update OUTPUT_LOCATION first):
   ```bash
   chmod +x run-athena-queries.sh
   ./run-athena-queries.sh
   ```

## Log File Format

The sample logs follow this JSON structure:

```json
{
  "timestamp": "2024-01-01T10:15:23Z",
  "level": "INFO|WARN|ERROR",
  "user_id": "user123",
  "session_id": "sess_abc123",
  "action": "login|logout|view_page|api_call|payment|add_to_cart",
  "status": "success|error|failed",
  "ip_address": "192.168.1.100",
  "response_time_ms": 245,
  "page": "/dashboard",
  "endpoint": "/api/users",
  "error_code": "500",
  "error_message": "Internal server error",
  "user_agent": "Mozilla/5.0",
  "product_id": "prod_001"
}
```

## SQL Queries Overview

### 1. Error Rate Analysis (`error_rate_analysis.sql`)
- Overall error rate
- Error rate by hour/day
- Error rate by error code
- Error rate by endpoint
- Top error messages

### 2. User Activity Analysis (`user_activity_analysis.sql`)
- Daily Active Users (DAU)
- Most active users
- User actions breakdown
- Session analysis
- Page views analysis
- User retention

### 3. Performance Metrics (`performance_metrics.sql`)
- Overall performance metrics (avg, p95, p99)
- Performance by action type
- Performance by endpoint
- Performance trends
- Slow requests analysis
- Throughput analysis

### 4. General Metrics (`general_metrics.sql`)
- System health summary
- Log level distribution
- Action type distribution
- Status distribution
- User agent distribution
- Activity timeline

## Manual Table Creation (Alternative to Crawler)

If you prefer manual table creation, use the DDL in `athena-table-definitions/create_table.sql`:

1. Update the `LOCATION` to your S3 bucket path
2. Run the CREATE TABLE statement in Athena Query Editor
3. Optionally add partitions:
   ```sql
   MSCK REPAIR TABLE app_logs;
   ```

## Automating Crawler Runs

The crawler can be scheduled to run automatically:

```bash
# Schedule daily at 2 AM UTC
aws glue put-crawler-schedule \
    --crawler-name app-logs-crawler \
    --schedule-expression "cron(0 2 * * ? *)"
```

Or configure via AWS Glue Console → Crawlers → Schedule.

## Cost Optimization Tips

1. **Partitioning**: Use date-based partitioning to reduce data scanned
2. **Compression**: Use compressed formats (GZIP, Parquet) for logs
3. **Lifecycle Policies**: Archive old logs to Glacier/Deep Archive
4. **Query Result Caching**: Enable result caching in Athena
5. **Columnar Format**: Convert to Parquet for better performance

## Troubleshooting

### Crawler Not Finding Tables
- Verify S3 path is correct
- Check IAM permissions
- Ensure log files are in valid JSON format
- Check crawler logs in CloudWatch

### Athena Query Errors
- Verify table exists in Glue Data Catalog
- Check S3 bucket permissions
- Ensure query result location is configured
- Verify data format matches schema

### Permission Issues
- Ensure Glue service role has S3 read permissions
- Verify Athena can access Glue Data Catalog
- Check bucket policies and ACLs

## Next Steps

1. **Set up CloudWatch Dashboards** for monitoring
2. **Create Lambda functions** to automate log ingestion
3. **Set up alerts** based on error rates
4. **Implement log rotation** and archival policies
5. **Convert to Parquet format** for better performance
6. **Set up scheduled Athena queries** for reports

## Resources

- [AWS Athena Documentation](https://docs.aws.amazon.com/athena/)
- [AWS Glue Documentation](https://docs.aws.amazon.com/glue/)
- [AWS S3 Documentation](https://docs.aws.amazon.com/s3/)
- [Athena SQL Reference](https://docs.aws.amazon.com/athena/latest/ug/functions-operators-reference-section.html)

## License

This project is provided as-is for educational and demonstration purposes.

