/*
Purpose: how large the VIC transfers were each day: typical size, spread, and the share in each size band.
Tables:  viction.transactions
Chart:   line chart of the percentiles, or stacked bars of the five percentage columns
Limits:  native VIC only, in VIC and not dollars. Token transfers are not in "value".
         Failed and zero-value transactions are left out. Percentiles are approximate.
Note:    "value" is stored in wei, so it is divided by 1e18 first. Without that, almost every transfer
         lands in the largest band.
*/
WITH transfers AS (
  SELECT
    block_date AS day,
    CAST(value AS DOUBLE) / 1e18 AS vic
  FROM viction.transactions
  WHERE value > 0 AND success AND block_date < CURRENT_DATE
), daily_stats AS (
  SELECT
    day,
    COUNT(*) AS num_transactions,
    SUM(vic) AS total_vic,
    AVG(vic) AS avg_vic,
    MAX(vic) AS max_vic,
    APPROX_PERCENTILE(vic, 0.10) AS p10_vic,
    APPROX_PERCENTILE(vic, 0.25) AS p25_vic,
    APPROX_PERCENTILE(vic, 0.50) AS p50_vic,
    APPROX_PERCENTILE(vic, 0.75) AS p75_vic,
    APPROX_PERCENTILE(vic, 0.90) AS p90_vic,
    COUNT_IF(vic < 1) * 100.0 / COUNT(*) AS under_1_vic_pct,
    COUNT_IF(vic >= 1 AND vic < 10) * 100.0 / COUNT(*) AS from_1_to_10_vic_pct,
    COUNT_IF(vic >= 10 AND vic < 100) * 100.0 / COUNT(*) AS from_10_to_100_vic_pct,
    COUNT_IF(vic >= 100 AND vic < 1000) * 100.0 / COUNT(*) AS from_100_to_1000_vic_pct,
    COUNT_IF(vic >= 1000) * 100.0 / COUNT(*) AS over_1000_vic_pct
  FROM transfers
  GROUP BY 1
)
SELECT
  *,
  p75_vic - p25_vic AS interquartile_range,
  (p75_vic - p25_vic) / NULLIF(p50_vic, 0) AS spread_ratio
FROM daily_stats
ORDER BY day DESC
