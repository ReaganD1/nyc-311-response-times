-- Question: does Elmhurst (Community Board 4, shared with Corona) wait longer than the rest of Queens?
-- Compared one complaint at a time. An overall figure would mostly show which complaints an area makes.
WITH top AS (
  SELECT complaint FROM clean_requests WHERE community_board = '04 QUEENS'
  GROUP BY complaint ORDER BY count(*) DESC LIMIT 10
)
SELECT r.complaint,
  count(*) FILTER (WHERE community_board = '04 QUEENS')                                              AS elmhurst_requests,
  round(100.0 * avg(closed_in_7_days::int) FILTER (WHERE community_board = '04 QUEENS'), 1)          AS elmhurst_7_day_pct,
  round(100.0 * avg(closed_in_7_days::int) FILTER (WHERE community_board <> '04 QUEENS'), 1)         AS rest_of_queens_7_day_pct,
  round(100.0 * avg(closed_in_7_days::int) FILTER (WHERE community_board = '04 QUEENS')
      - 100.0 * avg(closed_in_7_days::int) FILTER (WHERE community_board <> '04 QUEENS'), 1)         AS difference_points
FROM clean_requests r JOIN top USING (complaint)
GROUP BY r.complaint
ORDER BY difference_points;
