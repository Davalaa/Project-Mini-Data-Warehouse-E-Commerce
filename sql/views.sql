create or replace view vw_orders_enriched as
select
  fo.order_id,
  fo.event_ts,
  fo.amount,
  dd.date_value as order_date,
  du.user_id,
  du.email as user_email
from fact_orders fo
join dim_date dd
  on dd.date_id = fo.date_id
join dim_user du
  on du.user_sk = fo.user_sk;

create or replace view vw_orders_with_status_today as
select
  v.*,
  s.status,
  s.status_updated_at,
  s.snapshot_loaded_at
from vw_orders_enriched v
left join fact_order_status_snapshot s
  on s.order_id = v.order_id
 and s.snapshot_date_id = (select date_id from dim_date where date_value = current_date);
