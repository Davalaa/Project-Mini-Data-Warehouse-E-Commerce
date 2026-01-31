with src as (
  select
    o.order_id,
    o.user_id,
    o.event_ts,
    o.amount,
    date(o.event_ts) as order_date
  from stg_orders o
),
lk_user as (
  select
    s.*,
    du.user_sk
  from src s
  left join dim_user du
    on du.user_id = s.user_id
   and du.is_current = true
),
lk_date as (
  select
    u.*,
    dd.date_id
  from lk_user u
  left join dim_date dd
    on dd.date_value = u.order_date
),
valid_rows as (
  select *
  from lk_date
  where user_sk is not null
    and date_id is not null
),
invalid_rows as (
  select
    order_id,
    user_id,
    event_ts,
    amount,
    case
      when user_sk is null and date_id is null then 'missing_user_and_date'
      when user_sk is null then 'missing_user'
      when date_id is null then 'missing_date'
      else 'unknown'
    end as reject_reason
  from lk_date
  where user_sk is null
     or date_id is null
),
ins_fact as (
  insert into fact_orders (order_id, user_sk, date_id, event_ts, amount)
  select
    v.order_id, v.user_sk, v.date_id, v.event_ts, v.amount
  from valid_rows v
  on conflict (order_id) do nothing
  returning order_id
)
insert into pending_fact_orders
  (order_id, user_id, event_ts, amount, reject_reason, last_attempt_at, retry_count)
select
  i.order_id, i.user_id, i.event_ts, i.amount, i.reject_reason, now(), 1
from invalid_rows i
on conflict (order_id) do update
set
  reject_reason   = excluded.reject_reason,
  last_attempt_at = now(),
  retry_count     = pending_fact_orders.retry_count + 1;

delete from pending_fact_orders p
where exists (
  select 1
  from fact_orders f
  where f.order_id = p.order_id
);
