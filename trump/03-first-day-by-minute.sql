/*
Purpose: how busy each minute was on the first full day of public trading, and how many wallets were buying.
Tables:  dex_solana.trades
Chart:   line chart, minute against transactions and unique_buyers
Limits:  18 January 2025, UTC. Decentralised exchanges only. A minute with no trades has no row.
         unique_buyers counts wallets that bought TRUMP, and is per minute, so do not add the minutes up.
*/
WITH trades AS (
  SELECT
    block_time,
    trader_id,
    tx_id,
    token_bought_mint_address = '6p6xgHyF7AeE6TZkSmFsko444wqoP15icUSqi2jfGiPN' AS is_buy,
    CASE WHEN token_bought_mint_address = '6p6xgHyF7AeE6TZkSmFsko444wqoP15icUSqi2jfGiPN'
      THEN token_bought_amount ELSE token_sold_amount END AS trump_amount,
    amount_usd
  FROM dex_solana.trades
  WHERE block_month = DATE '2025-01-01'
    AND block_time >= TIMESTAMP '2025-01-18 00:00:00'
    AND block_time < TIMESTAMP '2025-01-19 00:00:00'
    AND '6p6xgHyF7AeE6TZkSmFsko444wqoP15icUSqi2jfGiPN' IN (token_bought_mint_address, token_sold_mint_address)
)
SELECT
  DATE_TRUNC('minute', block_time) AS minute,
  COUNT(DISTINCT tx_id) AS transactions,
  COUNT(DISTINCT CASE WHEN is_buy THEN trader_id END) AS unique_buyers,
  COUNT(DISTINCT CASE WHEN NOT is_buy THEN trader_id END) AS unique_sellers,
  SUM(amount_usd) AS volume_usd,
  SUM(amount_usd) / NULLIF(SUM(trump_amount), 0) AS avg_price_usd
FROM trades
WHERE trump_amount > 0 AND amount_usd > 0
GROUP BY 1
ORDER BY 1
