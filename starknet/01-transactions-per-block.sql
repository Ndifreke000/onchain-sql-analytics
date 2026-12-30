/*
Purpose: whether Starknet blocks are getting fuller, or one busy day only makes it look that way.
Tables:  starknet.blocks
Chart:   line chart, day against avg_transactions and three_day_moving_avg
Limits:  shows the last 7 complete UTC days. Three earlier days are read as well, so the first day shown
         already has a full three-day average and a change from the day before.
         The moving average gives each day equal weight, however many blocks it had.
         Fuller blocks can also mean fewer blocks, so read it beside blocks_per_day.
*/
WITH daily_stats AS (
  SELECT
    "date" AS day,
    COUNT(*) AS blocks_per_day,
    AVG(tx_count) AS avg_tx_per_block,
    MAX(tx_count) AS max_tx_in_block,
    MIN(tx_count) AS min_tx_in_block,
    STDDEV(tx_count) AS tx_stddev
  FROM starknet.blocks
  WHERE "date" >= CURRENT_DATE - INTERVAL '10' DAY AND "date" < CURRENT_DATE
  GROUP BY 1
), with_history AS (
  SELECT
    *,
    AVG(avg_tx_per_block) OVER (ORDER BY day ROWS BETWEEN 2 PRECEDING AND CURRENT ROW) AS three_day_avg,
    LAG(avg_tx_per_block) OVER (ORDER BY day) AS previous_avg
  FROM daily_stats
)
SELECT
  day,
  blocks_per_day,
  ROUND(avg_tx_per_block, 2) AS avg_transactions,
  ROUND(three_day_avg, 2) AS three_day_moving_avg,
  ROUND((avg_tx_per_block / NULLIF(previous_avg, 0) - 1) * 100, 2) AS daily_change_pct,
  min_tx_in_block,
  max_tx_in_block,
  ROUND(tx_stddev, 2) AS transaction_stddev
FROM with_history
WHERE day >= CURRENT_DATE - INTERVAL '7' DAY
ORDER BY day DESC
