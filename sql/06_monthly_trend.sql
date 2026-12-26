-- Question: how does the workload change through the year?
WITH monthly AS (
  SELECT date_trunc('month', created_date)::date                   AS month,
    count(*)                                                       AS requests,
    count(*) FILTER (WHERE complaint = 'Heat/Hot Water')           AS heat_requests,
    round(100.0 * avg(closed_in_7_days::int), 1)                   AS closed_in_7_days_pct
  FROM clean_requests GROUP BY 1
)
SELECT month, requests,
  requests - lag(requests) OVER (ORDER BY month)                   AS change_from_last_month,
  heat_requests, closed_in_7_days_pct
FROM monthly ORDER BY month;
