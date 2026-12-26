-- Question: how fast does each city agency close requests?
-- The median is the middle request. An average would be pulled up by a few that took a year.
SELECT agency,
  count(*)                                                                                   AS requests,
  round((percentile_cont(0.5) WITHIN GROUP (ORDER BY days_to_close))::numeric, 2)            AS median_days,
  round((percentile_cont(0.9) WITHIN GROUP (ORDER BY days_to_close))::numeric, 2)            AS slowest_10_pct_days,
  round(100.0 * avg(closed_in_7_days::int), 1)                                               AS closed_in_7_days_pct,
  round(100.0 * avg(closed_in_30_days::int), 1)                                              AS closed_in_30_days_pct
FROM clean_requests
GROUP BY agency
HAVING count(*) >= 1000
ORDER BY closed_in_30_days_pct;
