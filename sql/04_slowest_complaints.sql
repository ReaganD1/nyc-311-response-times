-- Question: which common complaints wait the longest?
-- Requests that are still open count as "not closed in 30 days", so slow agencies cannot hide them.
SELECT complaint, agency,
  count(*)                                                                        AS requests,
  round((percentile_cont(0.5) WITHIN GROUP (ORDER BY days_to_close))::numeric, 1) AS median_days,
  round(100.0 * avg(closed_in_30_days::int), 1)                                   AS closed_in_30_days_pct
FROM clean_requests
GROUP BY complaint, agency
HAVING count(*) >= 2000
ORDER BY closed_in_30_days_pct
LIMIT 15;
