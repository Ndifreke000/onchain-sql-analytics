/*
Purpose: how many different addresses sent a transaction each day, and how many different addresses received one.
Tables:  viction.transactions
Chart:   line chart, day against daily_active_addresses
Limits:  an address is not a person. One person can own many, and some are bots.
         receiving_addresses counts wallets and contracts together. It was called "active contracts" before.
*/
SELECT
  block_date AS day,
  COUNT(DISTINCT "from") AS daily_active_addresses,
  COUNT(DISTINCT "to") AS receiving_addresses
FROM viction.transactions
WHERE block_date < CURRENT_DATE
GROUP BY 1
ORDER BY 1 DESC
