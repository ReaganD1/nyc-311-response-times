-- Step 1. Run this once in a new database called nyc_311, then import the CSV (the README shows how).
CREATE TABLE requests (
  unique_key             bigint PRIMARY KEY,      -- the import stops if a request appears twice
  created_date           timestamp NOT NULL,
  closed_date            timestamp,               -- empty if the request was never closed
  agency                 text,
  complaint_type         text,
  descriptor             text,
  status                 text,
  community_board        text,
  incident_zip           text,                    -- text, not a number: zip codes are labels
  open_data_channel_type text
);
