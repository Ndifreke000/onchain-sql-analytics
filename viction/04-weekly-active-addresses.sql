/*
Purpose: how many different addresses sent or received a transaction each week.
Tables:  viction.transactions
Chart:   bar chart, week against weekly_active_addresses
Limits:  an address active on five days counts once, so this is not the sum of the daily figures in 03.
         receiving_addresses counts wallets and contracts together. The unfinished week is left out.
*/
SELECT
  DATE_TRUNC('week', block_time) AS week,
  COUNT(DISTINCT "from") AS weekly_active_addresses,
  COUNT(DISTINCT "to") AS receiving_addresses
FROM viction.transactions
WHERE block_date < DATE_TRUNC('week', CURRENT_DATE)
GROUP BY 1
ORDER BY 1 DESC
