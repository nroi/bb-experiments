#!/usr/bin/env bash
set -euo pipefail

bucket=$(jq -r .bucket)
export AWS_ACCESS_KEY_ID=$STACKIT_S3_ACCESS_KEY_ID
export AWS_SECRET_ACCESS_KEY=$STACKIT_S3_SECRET_ACCESS_KEY

summary=$(duckdb -markdown <<SQL
.output /dev/null
INSTALL httpfs; LOAD httpfs; INSTALL aws; LOAD aws;
CREATE SECRET focus_export (
    TYPE s3,
    PROVIDER credential_chain,
    CHAIN 'env',
    ENDPOINT 'object.storage.eu01.onstackit.cloud',
    REGION 'eu01',
    URL_STYLE 'path',
    USE_SSL true
);
.output
SELECT strftime(BillingPeriodStart, '%Y-%m') AS BillingPeriod,
       SubAccountName,
       round(sum(BilledCost), 2) AS BilledCost
FROM read_csv('s3://$bucket/**/*.csv.gz', union_by_name = true)
GROUP BY ALL
ORDER BY BillingPeriod DESC, BilledCost DESC;
SQL
)

jq -n --arg summary "$summary" '{summary: $summary}'
