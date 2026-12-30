/*
Purpose: of the addresses that first appeared in a given week, what share came back in each later week.
Tables:  viction.transactions
Chart:   heat map, cohort_week down, weeks_since_first across, retention_rate as the colour
Limits:  week 0 is always 100. An address that skips a week and returns later is counted again when it returns.
         A week with no returning addresses has no row. The unfinished week is left out, or it would look like a drop.
*/
WITH weekly_activity AS (
  SELECT DISTINCT
    "from" AS address,
    DATE_TRUNC('week', block_time) AS activity_week
  FROM viction.transactions
  WHERE block_date < DATE_TRUNC('week', CURRENT_DATE)
), cohorts AS (
  SELECT
    address,
    MIN(activity_week) AS cohort_week
  FROM weekly_activity
  GROUP BY 1
), cohort_sizes AS (
  SELECT
    cohort_week,
    COUNT(*) AS cohort_size
  FROM cohorts
  GROUP BY 1
)
SELECT
  c.cohort_week,
  a.activity_week,
  DATE_DIFF('week', c.cohort_week, a.activity_week) AS weeks_since_first,
  s.cohort_size,
  COUNT(*) AS retained_users,
  COUNT(*) * 100.0 / s.cohort_size AS retention_rate
FROM cohorts AS c
JOIN weekly_activity AS a ON a.address = c.address
JOIN cohort_sizes AS s ON s.cohort_week = c.cohort_week
GROUP BY 1, 2, 3, 4
ORDER BY 1 DESC, 2
