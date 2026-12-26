-- Question: when heat or hot water is out, which part of Queens waits the longest?
-- One complaint type, one agency (HPD), so the neighborhoods can be compared fairly.
SELECT rank() OVER (ORDER BY percentile_cont(0.5) WITHIN GROUP (ORDER BY days_to_close) DESC) AS slowest_rank,
  community_board,
  count(*)                                                                        AS requests,
  round((percentile_cont(0.5) WITHIN GROUP (ORDER BY days_to_close))::numeric, 2) AS median_days,
  round(100.0 * avg(closed_in_7_days::int), 1)                                    AS closed_in_7_days_pct
FROM clean_requests
WHERE complaint = 'Heat/Hot Water' AND community_board ~ '^(0[1-9]|1[0-4]) QUEENS$'   -- the 14 real boards
GROUP BY community_board
ORDER BY slowest_rank;
