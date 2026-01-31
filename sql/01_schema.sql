-- =========================
-- SCHEMA: MINI DW ECOMMERCE
-- =========================

-- =========================
-- STAGING (RAW)
-- =========================

create table if not exists stg_users (
  user_id    bigint not null,
  email      text not null,
  created_at timestamp not null,
  updated_at timestamp not null
);

create table if not exists stg_orders (
  order_id   bigint primary key,
  user_id    bigint not null,
  event_ts   timestamp not null,
  amount     numeric(18,2) not null
);

create table if not exists stg_order_status (
  order_id   bigint primary key,
  status     text not null,
  updated_at timestamp not null
);

-- =========================
-- DIMENSIONS
-- =========================

create table if not exists dim_date (
  date_id     int primary key,
  date_value  date not null unique,
  year        int not null,
  month       int not null,
  day         int not null,
  weekday     int not null,
  is_weekend  boolean not null
);

create table if not exists dim_user (
  user_sk      bigserial primary key,
  user_id      bigint not null,
  email        text,

  effective_ts timestamptz not null default now(),
  end_ts       timestamptz,
  is_current   boolean not null default true,

  hashdiff     text not null,
  created_at   timestamptz not null default now()
);

create unique index if not exists ux_dim_user_current
on dim_user(user_id)
where is_current;

create index if not exists ix_dim_user_user_id on dim_user(user_id);
create index if not exists ix_dim_user_is_current on dim_user(is_current);

-- =========================
-- FACTS (dibuat sekarang, diisi nanti)
-- =========================

create table if not exists fact_orders (
  order_id  bigint primary key,
  user_sk   bigint not null references dim_user(user_sk),
  date_id   int not null references dim_date(date_id),
  event_ts  timestamp not null,
  amount    numeric(18,2) not null,
  loaded_at timestamptz not null default now()
);

create table if not exists pending_fact_orders (
  order_id         bigint primary key,
  user_id          bigint not null,
  event_ts         timestamp not null,
  amount           numeric(18,2) not null,
  reject_reason    text not null,
  first_seen_at    timestamptz not null default now(),
  last_attempt_at  timestamptz not null default now(),
  retry_count      int not null default 0
);

create table if not exists fact_order_status_snapshot (
  snapshot_date_id   int not null references dim_date(date_id),
  order_id           bigint not null,
  status             text not null,
  status_updated_at  timestamp not null,
  user_sk            bigint null references dim_user(user_sk),
  order_date_id      int null references dim_date(date_id),
  snapshot_loaded_at timestamptz not null default now(),
  primary key (snapshot_date_id, order_id)
);

create index if not exists idx_fact_snapshot_order
on fact_order_status_snapshot (order_id);

create index if not exists idx_fact_orders_date
on fact_orders (date_id);
