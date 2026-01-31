# Mini Data Warehouse – E-Commerce

End-to-end **mini data warehouse** project built with **PostgreSQL** and **Python**.  
Project ini mensimulasikan pipeline data engineering dari raw data sampai siap dipakai untuk analitik.

---

## 1. Project Objective

Tujuan project ini adalah membangun **mini data warehouse** dengan praktik data engineering yang benar, meliputi:

- Dimensional modeling
- Slowly Changing Dimension (SCD Type 2)
- Fact table dengan surrogate key
- Snapshot fact untuk data yang berubah (order status)
- Handling late-arriving dan invalid data
- Python-based orchestration

Project ini dibuat sebagai **portfolio Data Engineer** (junior–mid level).

---

## 2. Data Architecture

### Data Flow

staging (stg_*)
↓
dimensions (dim_user, dim_date)
↓
fact_orders
↓
fact_order_status_snapshot
↓
views & KPI queries


### Layer Explanation

- **Staging**  
  Simulasi raw data source (users, orders, order status).

- **Dimensions**  
  - `dim_user`: SCD Type 2 (menyimpan histori perubahan user)
  - `dim_date`: calendar dimension

- **Fact**  
  - `fact_orders`: transaksi order (grain: 1 row per order)

- **Snapshot**  
  - `fact_order_status_snapshot`: status order per hari

- **Consumption**  
  - SQL views dan KPI queries untuk analitik

---

## 3. Core Schema Design

### dim_user (SCD Type 2)

- Business key: `user_id`
- Surrogate key: `user_sk`
- Menyimpan histori perubahan atribut user (email)
- Hanya **1 row aktif** (`is_current = true`) per user

### fact_orders

- Grain: 1 row per `order_id`
- Menggunakan `user_sk` (bukan `user_id`)
- Join ke `dim_date` menggunakan `date_id`

### fact_order_status_snapshot

- Grain: `(snapshot_date_id, order_id)`
- Menyimpan status order **per hari**
- Idempotent (upsert per hari)

---

## 4. SQL Folder Structure
sql/
├── 01_schema.sql
├── 02_seed_dim_date.sql
├── seed_staging.sql
├── load_dim_user_scd2.sql
├── load_fact_orders.sql
├── load_fact_order_status_snapshot.sql
├── views.sql
├── kpis.sql
└── checks.sql


## 5. How to Run the Pipeline (SOP)

### Option A — Manual (pgAdmin)

Run SQL files in the following order:

1. `01_schema.sql`
2. `02_seed_dim_date.sql`
3. `seed_staging.sql`
4. Reset `dim_user` (run once):
   ```sql
   truncate table dim_user restart identity;
5.load_dim_user_scd2.sql
6.load_fact_orders.sql
7.load_fact_order_status_snapshot.sql
8.views.sql
9.kpis.sql
10.checks.sql

# python src/run_pipeline.py
Pipeline akan:

menjalankan SQL files secara berurutan

fail-fast jika ada error

rollback jika pipeline gagal

## 6. Example KPI
KPI — Order Count by Status (Today)
select
  status,
  count(*) as orders
from fact_order_status_snapshot
where snapshot_date_id = (
  select date_id
  from dim_date
  where date_value = current_date
)
group by status;

Interpretation:
-Menunjukkan kondisi operasional order hari ini
-Digunakan untuk monitoring payment & fulfillment

## 7.Data Quality Handling

-Order tanpa user atau tanggal valid akan masuk ke pending_fact_orders
-Pending data akan di-retry otomatis saat data referensi tersedia
-Pending yang sudah berhasil diproses akan dibersihkan

## 8. Technology Stack

-PostgreSQL
-Python 3
-psycopg
-python-dotenv

## 9. Future Improvements

-Incremental load (berdasarkan timestamp)
-Table partitioning untuk fact tables
-Automated data quality tests
-Scheduling (cron / Airflow)