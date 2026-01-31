INSERT INTO dim_date (date_id, date_value, year, month, day, weekday, is_weekend)
SELECT
  (EXTRACT(YEAR FROM d)::INT * 10000
   + EXTRACT(MONTH FROM d)::INT * 100
   + EXTRACT(DAY FROM d)::INT) AS date_id,
  d::DATE AS date_value,
  EXTRACT(YEAR FROM d)::INT AS year,
  EXTRACT(MONTH FROM d)::INT AS month,
  EXTRACT(DAY FROM d)::INT AS day,
  EXTRACT(ISODOW FROM d)::INT AS weekday,
  (EXTRACT(ISODOW FROM d)::INT IN (6,7)) AS is_weekend
FROM generate_series(DATE '2023-01-01', DATE '2026-12-31', INTERVAL '1 day') AS d
ON CONFLICT (date_id) DO NOTHING;

SELECT COUNT(*) AS dim_date_rows FROM dim_date;

SELECT
  table_name
FROM information_schema.tables
WHERE table_schema = 'public'
  AND table_name IN (
    'stg_users','stg_orders','stg_order_status',
    'dim_date','dim_user',
    'fact_orders','pending_fact_orders','fact_order_status_snapshot'
  )
ORDER BY table_name;

