/*
Purpose: how many transactions Viction handled each day, how much gas they used and how many succeeded.
Tables:  viction.transactions
Chart:   line chart, day against daily_transactions
Limits:  complete UTC days only, so today is left out. Counts all transactions, including automated ones.
*/
SELECT
  block_date AS day,
  COUNT(*) AS daily_transactions,
  AVG(gas_used) AS avg_gas_per_tx,
  COUNT_IF(success) * 100.0 / COUNT(*) AS success_rate_pct
FROM viction.transactions
WHERE block_date < CURRENT_DATE
GROUP BY 1
ORDER BY 1 DESC
