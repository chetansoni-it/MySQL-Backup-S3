#!/bin/bash
#
# Backup MySQL Docker container and upload directly to S3 (no local storage)
#

# Load environment variables
ENV_FILE="$(dirname "$0")/.env"
if [ -f "$ENV_FILE" ]; then
    export $(grep -v '^#' "$ENV_FILE" | xargs)
else
    echo "❌ .env file not found!"
    exit 1
fi

# Export AWS credentials
export AWS_ACCESS_KEY_ID
export AWS_SECRET_ACCESS_KEY
export AWS_DEFAULT_REGION="$AWS_REGION"

# Date and folder structure
DATE=$(date +"%Y-%m-%d_%H-%M-%S")
YEAR=$(date +"%Y")
MONTH=$(date +"%m")
DAY=$(date +"%d")

# S3 path: s3://bucket/Backups/project_name/YYYY/MM/DD/
S3_PATH="${S3_BUCKET}/${YEAR}/${MONTH}/${DAY}/"

echo "📦 Starting backup for $DATABASE_NAME from container $CONTAINER_NAME ..."

# Dump MySQL database and upload directly to S3
docker exec "$CONTAINER_NAME" mysqldump -u"$MYSQL_USER" -p"$MYSQL_PASSWORD" "$DATABASE_NAME" \
    | gzip | aws s3 cp - "$S3_PATH${DATABASE_NAME}_${DATE}.sql.gz"

if [ $? -eq 0 ]; then
    echo "✅ Backup uploaded to S3: $S3_PATH${DATABASE_NAME}_${DATE}.sql.gz"
else
    echo "❌ Backup failed!"
    exit 1
fi
 
