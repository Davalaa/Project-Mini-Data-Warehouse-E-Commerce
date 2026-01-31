with stg_dedup as (
  select distinct on (user_id)
    user_id,
    email,
    updated_at
  from stg_users
  order by user_id, updated_at desc
),
stg_prepared as (
  select
    user_id,
    email,
    md5(coalesce(email,'')) as hashdiff
  from stg_dedup
),
current_dim as (
  select user_id, hashdiff
  from dim_user
  where is_current = true
),
to_change as (
  select s.*
  from stg_prepared s
  join current_dim d on d.user_id = s.user_id
  where d.hashdiff <> s.hashdiff
),
closed as (
  update dim_user d
  set is_current = false,
      end_ts = now()
  from to_change c
  where d.user_id = c.user_id
    and d.is_current = true
  returning d.user_id
),
ins_changed as (
  insert into dim_user (user_id, email, effective_ts, end_ts, is_current, hashdiff, created_at)
  select c.user_id, c.email, now(), null, true, c.hashdiff, now()
  from to_change c
  join closed x on x.user_id = c.user_id
  returning user_id
)
insert into dim_user (user_id, email, effective_ts, end_ts, is_current, hashdiff, created_at)
select s.user_id, s.email, now(), null, true, s.hashdiff, now()
from stg_prepared s
left join current_dim d on d.user_id = s.user_id
where d.user_id is null;
