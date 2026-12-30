/*
Purpose: which contract functions are called most, and whether that is steady or down to one busy day.
Tables:  starknet.calls
Chart:   bar chart, function_name against total_calls, or a table
Limits:  last 30 complete UTC days, top 20. Starknet stores a hash of the function name (the selector), not the
         name. The list below turns common ones back into names. Others show as "unknown" with their selector.
         Different contracts can use the same function name. Only call_type CALL is counted, so a proxy passing
         a call to its own code does not count it twice. Unique counts are approximate (standard error about 2.3%).
Note:    an earlier version grouped by entry_point_type, which has only three values, called it the function
         name, and added up daily unique callers, which counts a returning caller once per day.
*/
WITH function_names (selector, function_name) AS (
  VALUES
    (0x015d40a3d6ca2ac30f4031e42be28da9b056fef9bb7357ac5e85627ee876e5ad, '__execute__'),
    (0x0162da33a4585851fe8d3af3c2a9c60b557814e221e0d4f30ff0b2189d9c7775, '__validate__'),
    (0x0083afd3f4caedc6eebf44246fe54e38c95e3179a5ec9ea81740eca5b482d12e, 'transfer'),
    (0x0041b033f4a31df8067c24d1e9b550a2ce75fd4a29e1147af9752174f0e6cb20, 'transferFrom'),
    (0x03704ffe8fba161be0e994951751a5033b1462b918ff785c0a636be718dfdb68, 'transfer_from'),
    (0x0219209e083275171774dab1df80982e9df2096516f06319c5c6d71ae0a8480c, 'approve'),
    (0x02e4263afad30923c891518314c3c95dbe830a16874e8abc5777a9a20b54c76e, 'balanceOf'),
    (0x035a73cd311a05d46deda634c5ee045db92f811b4e74bca4437fcb5302b7af33, 'balance_of'),
    (0x015543c3708653cda9d418b4ccd3be11368e40636c10c44b18cfe756b6d88b29, 'swap'),
    (0x028ffe4ff0f226a9107253e17a904099aa4f63a02a5621de0576e5aa71bc5194, 'constructor')
), calls AS (
  SELECT
    block_date,
    entry_point_selector AS selector,
    caller_address,
    contract_address
  FROM starknet.calls
  WHERE block_date >= CURRENT_DATE - INTERVAL '30' DAY
    AND block_date < CURRENT_DATE
    AND call_type = 'CALL'
), daily AS (
  SELECT
    selector,
    block_date,
    COUNT(*) AS daily_calls
  FROM calls
  GROUP BY 1, 2
), daily_summary AS (
  SELECT
    selector,
    SUM(daily_calls) AS total_calls,
    MAX(daily_calls) AS busiest_day_calls,
    MIN(daily_calls) AS quietest_active_day_calls,
    COUNT(*) AS active_days
  FROM daily
  GROUP BY 1
), uniques AS (
  SELECT
    selector,
    APPROX_DISTINCT(caller_address) AS unique_callers,
    APPROX_DISTINCT(contract_address) AS unique_contracts
  FROM calls
  GROUP BY 1
)
SELECT
  COALESCE(n.function_name, 'unknown') AS function_name,
  d.selector,
  d.total_calls,
  ROUND(d.total_calls * 100.0 / SUM(d.total_calls) OVER (), 2) AS pct_of_all_calls,
  ROUND(d.total_calls / 30.0, 2) AS avg_daily_calls,
  d.busiest_day_calls,
  d.quietest_active_day_calls,
  d.active_days,
  u.unique_callers,
  u.unique_contracts
FROM daily_summary AS d
JOIN uniques AS u ON u.selector = d.selector
LEFT JOIN function_names AS n ON n.selector = d.selector
ORDER BY d.total_calls DESC
LIMIT 20
