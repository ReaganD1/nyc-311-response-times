-- Step 2. Can the data be trusted? Run after importing.
SELECT count(*)                                                     AS all_requests,       -- about 878,000
  min(created_date) AS first_request, max(created_date) AS last_request,
  count(*) FILTER (WHERE closed_date IS NULL)                       AS never_closed,
  count(*) FILTER (WHERE closed_date < created_date)                AS closed_before_opened,
  count(*) FILTER (WHERE community_board LIKE 'Unspecified%')       AS no_community_board
FROM requests;

-- A clean view that every other file uses. The original table is never changed.
CREATE OR REPLACE VIEW clean_requests AS
SELECT unique_key, created_date, closed_date, agency,
  initcap(complaint_type)                                           AS complaint,          -- HEAT/HOT WATER -> Heat/Hot Water
  community_board, status,
  EXTRACT(epoch FROM closed_date - created_date) / 86400.0          AS days_to_close,      -- empty if never closed
  COALESCE(closed_date <= created_date + interval '7 days', false)  AS closed_in_7_days,
  COALESCE(closed_date <= created_date + interval '30 days', false) AS closed_in_30_days
FROM requests
WHERE closed_date IS NULL OR closed_date >= created_date;           -- drop impossible dates
