/*
Purpose: whether a few accounts make most of the day's transactions.
Tables:  starknet.transactions
Chart:   stacked bars, day against pct_of_day, one colour per address, or a table
Limits:  last 30 complete UTC days, ten busiest accounts per day. The share is of all transactions that have a
         sender. L1 handler and account deployment transactions may have none, and are left out.
         An account is not a person.
Note:    an earlier version counted messages sent from Starknet to Ethereum, not transactions, so it
         showed bridges and not active accounts.
*/
WITH daily_activity AS (
  SELECT
    block_date AS day,
    sender_address AS address,
    COUNT(*) AS daily_transactions
  FROM starknet.transactions
  WHERE block_date >= CURRENT_DATE - INTERVAL '30' DAY
    AND block_date < CURRENT_DATE
    AND sender_address IS NOT NULL
  GROUP BY 1, 2
), ranked AS (
  SELECT
    day,
    address,
    daily_transactions,
    daily_transactions * 100.0 / SUM(daily_transactions) OVER (PARTITION BY day) AS pct_of_day,
    ROW_NUMBER() OVER (PARTITION BY day ORDER BY daily_transactions DESC, address) AS rank_in_day
  FROM daily_activity
)
SELECT day, rank_in_day, address, daily_transactions, pct_of_day
FROM ranked
WHERE rank_in_day <= 10
ORDER BY day, rank_in_day
