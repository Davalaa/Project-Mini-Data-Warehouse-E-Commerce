-- ==========================================
-- SNAPSHOT: fact_order_status_snapshot
-- Grain: (snapshot_date_id, order_id)
-- ==========================================

with snap as (
  -- snapshot date = hari ini
  select d.date_id as snapshot_date_id
  from dim_date d
  where d.date_value = current_date
),
src as (
  -- status latest per order_id dari staging
  select distinct on (s.order_id)
    s.order_id,
    s.status,
    s.updated_at as status_updated_at
  from stg_order_status s
  order by s.order_id, s.updated_at desc
),
enriched as (
  select
    snap.snapshot_date_id,
    src.order_id,
    src.status,
    src.status_updated_at,
    fo.user_sk,
    fo.date_id as order_date_id
  from src
  cross join snap
  left join fact_orders fo
    on fo.order_id = src.order_id
)
insert into fact_order_status_snapshot
  (snapshot_date_id, order_id, status, status_updated_at, user_sk, order_date_id)
select
  snapshot_date_id,
  order_id,
  status,
  status_updated_at,
  user_sk,
  order_date_id
from enriched
on conflict (snapshot_date_id, order_id) do update
set
  status = excluded.status,
  status_updated_at = excluded.status_updated_at,
  user_sk = excluded.user_sk,
  order_date_id = excluded.order_date_id,
  snapshot_loaded_at = now();
