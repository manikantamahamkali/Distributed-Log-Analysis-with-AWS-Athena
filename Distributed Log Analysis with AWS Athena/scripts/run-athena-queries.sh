#!/bin/bash

# Script to run Athena queries and save results
# Requires AWS CLI configured with appropriate permissions

DATABASE_NAME="app_logs_db"
OUTPUT_LOCATION="s3://your-bucket-name/athena-results/"
WORKGROUP="primary"

echo "Running Athena queries..."

# Create output location if it doesn't exist
aws s3api put-object --bucket $(echo $OUTPUT_LOCATION | cut -d'/' -f3) --key athena-results/ || true

# Function to run a query and save results
run_query() {
    local query_file=$1
    local query_name=$(basename "$query_file" .sql)
    
    echo "Running query: $query_name"
    
    # Read query from file
    QUERY=$(cat "$query_file")
    
    # Execute query
    QUERY_EXECUTION_ID=$(aws athena start-query-execution \
        --query-string "$QUERY" \
        --query-execution-context "Database=$DATABASE_NAME" \
        --result-configuration "OutputLocation=$OUTPUT_LOCATION" \
        --work-group $WORKGROUP \
        --query 'QueryExecutionId' \
        --output text)
    
    echo "Query execution ID: $QUERY_EXECUTION_ID"
    
    # Wait for query to complete
    while true; do
        STATUS=$(aws athena get-query-execution \
            --query-execution-id $QUERY_EXECUTION_ID \
            --query 'QueryExecution.Status.State' \
            --output text)
        
        if [ "$STATUS" == "SUCCEEDED" ]; then
            echo "Query completed successfully!"
            break
        elif [ "$STATUS" == "FAILED" ] || [ "$STATUS" == "CANCELLED" ]; then
            echo "Query failed or was cancelled. Status: $STATUS"
            aws athena get-query-execution --query-execution-id $QUERY_EXECUTION_ID
            break
        else
            echo "Query status: $STATUS. Waiting..."
            sleep 2
        fi
    done
    
    # Get results
    echo "Fetching results..."
    aws athena get-query-results \
        --query-execution-id $QUERY_EXECUTION_ID \
        --output table > "../query-results/${query_name}_results.txt"
    
    echo "Results saved to query-results/${query_name}_results.txt"
}

# Create results directory
mkdir -p ../query-results

# Run all queries
for query_file in ../sql-queries/*.sql; do
    if [ -f "$query_file" ]; then
        run_query "$query_file"
        echo "---"
    fi
done

echo "All queries completed!"

