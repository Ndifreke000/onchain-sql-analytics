/*
Purpose: which Solana exchanges and token pairs carried the TRUMP trading, hour by hour.
Tables:  dex_solana.trades
Chart:   stacked bars, hour against volume_usd, one colour per exchange_name
Limits:  18 to 24 January 2025, UTC. This is volume traded, not liquidity: it does not show how much money sat in
         a pool or how large a trade the pool could take. A route through two TRUMP pools counts in both.
*/
WITH trades AS (
  SELECT
    block_time,
    project,
    token_pair,
    tx_id,
    CASE WHEN token_bought_mint_address = '6p6xgHyF7AeE6TZkSmFsko444wqoP15icUSqi2jfGiPN'
      THEN token_bought_amount ELSE token_sold_amount END AS trump_amount,
    amount_usd
  FROM dex_solana.trades
  WHERE block_month = DATE '2025-01-01'
    AND block_time >= TIMESTAMP '2025-01-18 00:00:00'
    AND block_time < TIMESTAMP '2025-01-25 00:00:00'
    AND '6p6xgHyF7AeE6TZkSmFsko444wqoP15icUSqi2jfGiPN' IN (token_bought_mint_address, token_sold_mint_address)
)
SELECT
  DATE_TRUNC('hour', block_time) AS hour,
  project AS exchange_name,
  token_pair,
  COUNT(DISTINCT tx_id) AS transactions,
  SUM(amount_usd) AS volume_usd,
  SUM(amount_usd) / NULLIF(SUM(trump_amount), 0) AS avg_price_usd,
  COUNT_IF(amount_usd > 1000) AS trades_over_1000_usd
FROM trades
WHERE trump_amount > 0 AND amount_usd > 0
GROUP BY 1, 2, 3
ORDER BY hour DESC, volume_usd DESC
