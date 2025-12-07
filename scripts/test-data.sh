#!/bin/bash
set -e

# Get bucket name from terraform output
cd "$(dirname "$0")/../environments/dev"
RAW_BUCKET=$(terraform output -json s3_buckets | jq -r '.raw')
CRAWLER_NAME=$(terraform output -raw glue_crawler)

echo "📝 Creating test data..."
cat > /tmp/sales_data.csv << 'CSVDATA'
id,product,category,amount,region,date
1,Laptop,Electronics,1200.00,Berlin,2024-01-15
2,Phone,Electronics,800.00,Munich,2024-01-16
3,Desk,Furniture,350.00,Hamburg,2024-01-17
4,Chair,Furniture,150.00,Berlin,2024-01-18
5,Monitor,Electronics,400.00,Frankfurt,2024-01-19
6,Keyboard,Electronics,80.00,Munich,2024-01-20
7,Bookshelf,Furniture,200.00,Hamburg,2024-01-21
8,Mouse,Electronics,50.00,Berlin,2024-01-22
9,Lamp,Furniture,75.00,Frankfurt,2024-01-23
10,Headphones,Electronics,150.00,Munich,2024-01-24
CSVDATA

echo "📤 Uploading to s3://${RAW_BUCKET}/sales/"
aws s3 cp /tmp/sales_data.csv "s3://${RAW_BUCKET}/sales/"

echo "🔍 Starting Glue Crawler: ${CRAWLER_NAME}"
aws glue start-crawler --name "${CRAWLER_NAME}"

echo ""
echo "✅ Done! Crawler is running."
echo "   Check status: aws glue get-crawler --name ${CRAWLER_NAME} --query 'Crawler.State'"
echo ""
echo "   After crawler completes, query in Athena:"
echo "   SELECT category, SUM(amount) as total FROM sales GROUP BY category"
