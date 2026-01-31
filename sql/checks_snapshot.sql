-- pastiin snapshot untuk hari ini kebentuk
select *
from fact_order_status_snapshot
where snapshot_date_id = (
  select date_id from dim_date where date_value = current_date
)
order by order_id;

-- sanity: status_updated_at harus ada
select *
from fact_order_status_snapshot
where status_updated_at is null;

-- sanity: kalau order ada di fact_orders, user_sk & order_date_id harus terisi
select s.*
from fact_order_status_snapshot s
join fact_orders f on f.order_id = s.order_id
where s.user_sk is null
   or s.order_date_id is null;
