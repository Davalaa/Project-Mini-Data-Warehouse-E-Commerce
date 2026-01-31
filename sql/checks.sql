-- 1 current per user
select user_id, count(*)
from dim_user
where is_current = true
group by user_id
having count(*) > 1;

-- current must have end_ts null
select *
from dim_user
where is_current = true and end_ts is not null;

-- non-current must have end_ts filled
select *
from dim_user
where is_current = false and end_ts is null;

-- preview
select user_id, email, effective_ts, end_ts, is_current
from dim_user
order by user_id, effective_ts;
