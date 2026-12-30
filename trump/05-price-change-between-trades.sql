/*
Purpose: how far the TRUMP price jumped from one trade to the next, as a rough sign of a thin or nervous market.
Tables:  dex_solana.trades
Chart:   line chart, hour against median_change_pct
Limits:  18 to 24 January 2025, UTC. This is not price impact or slippage. A change between two trades can come from
         fees, from a buy following a sell, or from news, and not from the size of the trade.
         Trades are compared only within one exchange and token pair, which can still hold several pools.
         Trades under 10 US dollars are left out, because rounding makes their prices unreliable.
*/
WITH trades AS (
  SELECT
    block_time,
    project,
    token_pair,
    block_slot,
    tx_index,
    outer_instruction_index,
    inner_instruction_index,
    CASE WHEN token_bought_mint_address = '6p6xgHyF7AeE6TZkSmFsko444wqoP15icUSqi2jfGiPN'
      THEN token_bought_amount ELSE token_sold_amount END AS trump_amount,
    amount_usd
  FROM dex_solana.trades
  WHERE block_month = DATE '2025-01-01'
    AND block_time >= TIMESTAMP '2025-01-18 00:00:00'
    AND block_time < TIMESTAMP '2025-01-25 00:00:00'
    AND '6p6xgHyF7AeE6TZkSmFsko444wqoP15icUSqi2jfGiPN' IN (token_bought_mint_address, token_sold_mint_address)
), prices AS (
  SELECT
    block_time,
    amount_usd / trump_amount AS price,
    LAG(amount_usd / trump_amount) OVER (
      PARTITION BY project, token_pair
      ORDER BY block_slot, tx_index, outer_instruction_index, inner_instruction_index
    ) AS previous_price
  FROM trades
  WHERE trump_amount > 0 AND amount_usd >= 10
), changes AS (
  SELECT
    block_time,
    ABS(price / previous_price - 1) * 100 AS change_pct
  FROM prices
  WHERE previous_price IS NOT NULL
)
SELECT
  DATE_TRUNC('hour', block_time) AS hour,
  APPROX_PERCENTILE(change_pct, 0.5) AS median_change_pct,
  AVG(change_pct) AS avg_change_pct,
  APPROX_PERCENTILE(change_pct, 0.99) AS p99_change_pct,
  COUNT(*) AS trades_compared
FROM changes
GROUP BY 1
ORDER BY 1
