#!/bin/bash

# Setup S3 Bucket for Application Logs
# Replace YOUR_BUCKET_NAME with your actual bucket name
# Replace YOUR_REGION with your AWS region (e.g., us-east-1)

BUCKET_NAME="your-bucket-name"
REGION="us-east-1"

echo "Creating S3 bucket: $BUCKET_NAME"

# Create S3 bucket
aws s3 mb s3://$BUCKET_NAME --region $REGION

# Enable versioning (optional but recommended)
aws s3api put-bucket-versioning \
    --bucket $BUCKET_NAME \
    --versioning-configuration Status=Enabled

# Configure bucket for server-side encryption
aws s3api put-bucket-encryption \
    --bucket $BUCKET_NAME \
    --server-side-encryption-configuration '{
        "Rules": [{
            "ApplyServerSideEncryptionByDefault": {
                "SSEAlgorithm": "AES256"
            }
        }]
    }'

# Create folder structure
aws s3api put-object --bucket $BUCKET_NAME --key app-logs/

# Upload sample log files
echo "Uploading sample log files..."
aws s3 cp ../sample-logs/ s3://$BUCKET_NAME/app-logs/ --recursive

# Set up lifecycle policy (optional - to archive old logs)
cat > lifecycle-policy.json <<EOF
{
    "Rules": [
        {
            "Id": "ArchiveOldLogs",
            "Status": "Enabled",
            "Prefix": "app-logs/",
            "Transitions": [
                {
                    "Days": 90,
                    "StorageClass": "GLACIER"
                },
                {
                    "Days": 180,
                    "StorageClass": "DEEP_ARCHIVE"
                }
            ]
        }
    ]
}
EOF

aws s3api put-bucket-lifecycle-configuration \
    --bucket $BUCKET_NAME \
    --lifecycle-configuration file://lifecycle-policy.json

echo "S3 bucket setup complete!"
echo "Bucket: s3://$BUCKET_NAME"
echo "Logs location: s3://$BUCKET_NAME/app-logs/"

