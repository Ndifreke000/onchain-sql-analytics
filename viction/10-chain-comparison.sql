/*
Purpose: daily transaction counts on Viction beside Ethereum, Starknet and Bitcoin.
Tables:  viction.transactions, ethereum.transactions, starknet.transactions, bitcoin.transactions
Chart:   line chart, day against tx_count, one line per chain, log scale
Limits:  last 90 complete days, to keep the scan small. A transaction does not mean the same thing on each chain.
         avg_native_value is the average amount sent in the chain's own coin (VIC or ETH), counting zero-value
         calls. It is not a price and cannot be compared across chains. It is empty for Starknet, where transfers
         are contract calls, and for Bitcoin, where outputs include change returned to the sender.
*/
WITH daily AS (
  SELECT block_date AS day, 'Viction' AS chain, COUNT(*) AS tx_count,
    AVG(CAST(value AS DOUBLE)) / 1e18 AS avg_native_value
  FROM viction.transactions
  WHERE block_date >= CURRENT_DATE - INTERVAL '90' DAY AND block_date < CURRENT_DATE
  GROUP BY 1
  UNION ALL
  SELECT block_date, 'Ethereum', COUNT(*), AVG(CAST(value AS DOUBLE)) / 1e18
  FROM ethereum.transactions
  WHERE block_date >= CURRENT_DATE - INTERVAL '90' DAY AND block_date < CURRENT_DATE
  GROUP BY 1
  UNION ALL
  SELECT block_date, 'Starknet', COUNT(*), CAST(NULL AS DOUBLE)
  FROM starknet.transactions
  WHERE block_date >= CURRENT_DATE - INTERVAL '90' DAY AND block_date < CURRENT_DATE
  GROUP BY 1
  UNION ALL
  SELECT block_date, 'Bitcoin', COUNT(*), CAST(NULL AS DOUBLE)
  FROM bitcoin.transactions
  WHERE block_date >= CURRENT_DATE - INTERVAL '90' DAY AND block_date < CURRENT_DATE
  GROUP BY 1
)
SELECT day, chain, tx_count, avg_native_value
FROM daily
ORDER BY day, chain
