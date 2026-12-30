/*
Purpose: the same three measures as 01, by week, to smooth out quiet and busy days.
Tables:  viction.transactions
Chart:   bar chart, week against weekly_transactions
Limits:  weeks start on Monday, UTC. The current, unfinished week is left out.
*/
SELECT
  DATE_TRUNC('week', block_time) AS week,
  COUNT(*) AS weekly_transactions,
  AVG(gas_used) AS avg_gas_per_tx,
  COUNT_IF(success) * 100.0 / COUNT(*) AS success_rate_pct
FROM viction.transactions
WHERE block_date < DATE_TRUNC('week', CURRENT_DATE)
GROUP BY 1
ORDER BY 1 DESC
