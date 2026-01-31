-- 1) fact_orders harus punya FK match (harus selalu true kalau insert sukses)
select fo.*
from fact_orders fo
left join dim_user du on du.user_sk = fo.user_sk
where du.user_sk is null;

select fo.*
from fact_orders fo
left join dim_date dd on dd.date_id = fo.date_id
where dd.date_id is null;

-- 2) lihat isi fact
select *
from fact_orders
order by order_id;

-- 3) lihat pending (kalau ada)
select *
from pending_fact_orders
order by last_attempt_at desc;
