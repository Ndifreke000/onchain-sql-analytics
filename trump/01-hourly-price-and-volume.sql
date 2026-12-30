/*
Purpose: how the TRUMP price and trading volume moved, hour by hour, in the first week of public trading.
Tables:  dex_solana.trades
Chart:   line chart of avg_price_usd, with bars for volume_usd
Limits:  18 to 24 January 2025, UTC. Trades on decentralised exchanges only, not Binance, Coinbase and similar.
         avg_price_usd is weighted by trade size. low and high are the 5th and 95th percentile of trade prices,
         because single tiny trades can show nonsense prices. An hour with no trades has no row.
*/
WITH trades AS (
  SELECT
    block_time,
    tx_id,
    CASE WHEN token_bought_mint_address = '6p6xgHyF7AeE6TZkSmFsko444wqoP15icUSqi2jfGiPN'
      THEN token_bought_amount ELSE token_sold_amount END AS trump_amount,
    amount_usd
  FROM dex_solana.trades
  WHERE block_month = DATE '2025-01-01'
    AND block_time >= TIMESTAMP '2025-01-18 00:00:00'
    AND block_time < TIMESTAMP '2025-01-25 00:00:00'
    AND '6p6xgHyF7AeE6TZkSmFsko444wqoP15icUSqi2jfGiPN' IN (token_bought_mint_address, token_sold_mint_address)
), hourly AS (
  SELECT
    DATE_TRUNC('hour', block_time) AS hour,
    COUNT(DISTINCT tx_id) AS transactions,
    SUM(amount_usd) AS volume_usd,
    SUM(amount_usd) / SUM(trump_amount) AS avg_price_usd,
    APPROX_PERCENTILE(amount_usd / trump_amount, 0.05) AS low_price_usd,
    APPROX_PERCENTILE(amount_usd / trump_amount, 0.95) AS high_price_usd
  FROM trades
  WHERE trump_amount > 0 AND amount_usd > 0
  GROUP BY 1
)
SELECT
  *,
  (avg_price_usd / LAG(avg_price_usd) OVER (ORDER BY hour) - 1) * 100 AS price_change_pct
FROM hourly
ORDER BY hour
