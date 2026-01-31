import os
from pathlib import Path
import psycopg
from dotenv import load_dotenv

# load env
load_dotenv()

DB_CONFIG = {
    "host": os.getenv("DB_HOST"),
    "port": os.getenv("DB_PORT"),
    "dbname": os.getenv("DB_NAME"),
    "user": os.getenv("DB_USER"),
    "password": os.getenv("DB_PASSWORD"),
}

SQL_DIR = Path(__file__).parent.parent / "sql"

PIPELINE_STEPS = [
    "01_schema.sql",
    "02_seed_dim_date.sql",
    "seed_staging.sql",
    "load_dim_user_scd2.sql",
    "load_fact_orders.sql",
    "load_fact_order_status_snapshot.sql",
    "views.sql",
    "kpis.sql",
    "checks.sql",
]


def run_sql_file(conn, file_path: Path):
    print(f"\n▶ Running {file_path.name}")
    with file_path.open("r", encoding="utf-8") as f:
        sql = f.read()

    with conn.cursor() as cur:
        cur.execute(sql)


def main():
    print("🚀 Starting data warehouse pipeline")

    with psycopg.connect(**DB_CONFIG) as conn:
        conn.autocommit = False
        try:
            for step in PIPELINE_STEPS:
                run_sql_file(conn, SQL_DIR / step)

            conn.commit()
            print("\n✅ Pipeline finished successfully")

        except Exception as e:
            conn.rollback()
            print("\n❌ Pipeline failed")
            raise e


if __name__ == "__main__":
    main()
