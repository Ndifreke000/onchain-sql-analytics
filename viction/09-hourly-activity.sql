/*
Purpose: whether an hour was busier or quieter than usual for that weekday and time.
Tables:  viction.transactions
Chart:   heat map, day_name down, hour_of_day across, avg_transactions_this_hour as the colour
Limits:  times are UTC. "Usual" is the average of every matching hour in the table, including the hour itself.
         An hour with no transactions has no row, so it does not pull the average down.
Note:    in Trino, Monday is 1 and Sunday is 7. An earlier version expected Sunday to be 0 and left it blank.
*/
WITH hourly AS (
  SELECT
    DATE_TRUNC('hour', block_time) AS hour_start,
    COUNT(*) AS transaction_count
  FROM viction.transactions
  WHERE block_time < DATE_TRUNC('hour', NOW())
  GROUP BY 1
), with_average AS (
  SELECT
    hour_start,
    DAY_OF_WEEK(hour_start) AS day_number,
    HOUR(hour_start) AS hour_of_day,
    transaction_count,
    AVG(CAST(transaction_count AS DOUBLE)) OVER (
      PARTITION BY DAY_OF_WEEK(hour_start), HOUR(hour_start)
    ) AS avg_transactions_this_hour
  FROM hourly
)
SELECT
  hour_start,
  day_number,
  CASE day_number
    WHEN 1 THEN 'Monday'
    WHEN 2 THEN 'Tuesday'
    WHEN 3 THEN 'Wednesday'
    WHEN 4 THEN 'Thursday'
    WHEN 5 THEN 'Friday'
    WHEN 6 THEN 'Saturday'
    WHEN 7 THEN 'Sunday'
  END AS day_name,
  hour_of_day,
  transaction_count,
  avg_transactions_this_hour,
  transaction_count - avg_transactions_this_hour AS deviation_from_average,
  ROUND((transaction_count / avg_transactions_this_hour - 1) * 100, 2) AS percentage_deviation
FROM with_average
ORDER BY hour_start DESC
