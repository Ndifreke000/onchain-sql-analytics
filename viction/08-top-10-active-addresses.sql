/*
Purpose: the ten addresses that sent the most transactions, how many days they were active and how much VIC they sent.
Tables:  viction.transactions
Chart:   table
Limits:  very busy addresses are usually services or bots, not people. Counts all history in the table.
         Failed transactions count as activity, but their value never moved, so it is not added up.
*/
SELECT
  "from" AS address,
  COUNT(*) AS total_transactions,
  COUNT(DISTINCT block_date) AS active_days,
  COALESCE(SUM(CASE WHEN success THEN CAST(value AS DOUBLE) / 1e18 END), 0) AS total_vic_sent
FROM viction.transactions
GROUP BY 1
ORDER BY total_transactions DESC
LIMIT 10
