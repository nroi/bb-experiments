#!/usr/bin/env bash
set -euo pipefail

query=$(cat)
storage_account=$(jq -r .storage_account <<<"$query")
container=$(jq -r .container <<<"$query")

summary=$(duckdb -markdown <<SQL
.output /dev/null
INSTALL azure; LOAD azure;
SET azure_transport_option_type = 'curl';
CREATE SECRET focus_export (
    TYPE azure,
    PROVIDER credential_chain,
    CHAIN 'workload_identity',
    ACCOUNT_NAME '$storage_account'
);
.output
SELECT strftime(BillingPeriodStart, '%Y-%m') AS BillingPeriod,
       SubAccountName,
       BillingCurrency,
       round(sum(BilledCost), 2) AS BilledCost
FROM read_parquet('az://$container/**/*.parquet', union_by_name = true)
GROUP BY ALL
ORDER BY BillingPeriod DESC, BilledCost DESC;
SQL
)

jq -n --arg summary "$summary" '{summary: $summary}'
