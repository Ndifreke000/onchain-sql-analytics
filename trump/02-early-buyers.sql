/*
Purpose: which wallets bought the most TRUMP in the first week, and whether they kept it or sold it again.
Tables:  dex_solana.trades
Chart:   table
Limits:  18 to 24 January 2025, UTC. Shows trades on decentralised exchanges, not balances. Tokens sent between
         wallets, given to insiders or bought on a central exchange are missing, so this is not a list of holders.
         A trader can be a bot or a service trading for many people. net_trump can be negative if the wallet
         sold tokens it got some other way.
*/
WITH trades AS (
  SELECT
    trader_id,
    tx_id,
    token_bought_mint_address = '6p6xgHyF7AeE6TZkSmFsko444wqoP15icUSqi2jfGiPN' AS is_buy,
    CASE WHEN token_bought_mint_address = '6p6xgHyF7AeE6TZkSmFsko444wqoP15icUSqi2jfGiPN'
      THEN token_bought_amount ELSE token_sold_amount END AS trump_amount,
    amount_usd
  FROM dex_solana.trades
  WHERE block_month = DATE '2025-01-01'
    AND block_time >= TIMESTAMP '2025-01-18 00:00:00'
    AND block_time < TIMESTAMP '2025-01-25 00:00:00'
    AND '6p6xgHyF7AeE6TZkSmFsko444wqoP15icUSqi2jfGiPN' IN (token_bought_mint_address, token_sold_mint_address)
), wallets AS (
  SELECT
    trader_id,
    COUNT(DISTINCT tx_id) AS transactions,
    SUM(CASE WHEN is_buy THEN trump_amount ELSE 0 END) AS trump_bought,
    SUM(CASE WHEN is_buy THEN 0 ELSE trump_amount END) AS trump_sold,
    SUM(CASE WHEN is_buy THEN amount_usd ELSE 0 END) AS usd_spent
  FROM trades
  GROUP BY 1
)
SELECT
  trader_id,
  transactions,
  trump_bought,
  trump_sold,
  trump_bought - trump_sold AS net_trump,
  usd_spent,
  trump_bought * 100.0 / SUM(trump_bought) OVER () AS pct_of_all_bought
FROM wallets
WHERE trump_bought > 0
ORDER BY trump_bought DESC
LIMIT 100
