/*
Purpose: how many addresses sent their first transaction in each week.
Tables:  viction.transactions
Chart:   bar chart, week against new_addresses
Limits:  "new" means first seen in this table. If the table starts after the chain did,
         older addresses look new in its first weeks. The unfinished week is left out.
*/
WITH first_tx AS (
  SELECT
    "from" AS address,
    MIN(block_time) AS first_tx_time
  FROM viction.transactions
  WHERE block_date < DATE_TRUNC('week', CURRENT_DATE)
  GROUP BY 1
)
SELECT
  DATE_TRUNC('week', first_tx_time) AS week,
  COUNT(*) AS new_addresses
FROM first_tx
GROUP BY 1
ORDER BY 1 DESC
