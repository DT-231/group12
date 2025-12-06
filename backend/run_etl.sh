#!/bin/bash
# Script to run full ETL sync

echo "🚀 Starting ETL Sync..."

# Load environment variables
if [ -f .env ]; then
    export $(cat .env | grep -v '^#' | xargs)
fi

# Run ETL
psql -h $DB_HOST -p $DB_PORT -U $DB_USER -d $DB_NAME -c "SELECT * FROM integration.run_full_etl();"

echo "✅ ETL Sync Complete!"
