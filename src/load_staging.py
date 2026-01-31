import pandas as pd
from db import get_conn

DATA_DIR = "data"

FILES = {
    "stg_users": f"{DATA_DIR}/users.csv",
    "stg_orders": f"{DATA_DIR}/orders.csv",
    "stg_order_status": f"{DATA_DIR}/order_status.csv",
}

def load_table(conn, table_name: str, csv_path: str):
    df = pd.read_csv(csv_path)

    # basic sanity: fail fast kalau kolom kosong
    if df.empty:
        raise ValueError(f"{csv_path} kosong. Isi dulu datanya.")

    with conn.cursor() as cur:
        # Truncate staging biar repeatable (staging boleh overwrite)
        cur.execute(f"TRUNCATE TABLE {table_name};")

        # Insert pakai executemany style lewat pandas -> tuples
        cols = list(df.columns)
        placeholders = ",".join(["%s"] * len(cols))
        colnames = ",".join(cols)

        sql = f"INSERT INTO {table_name} ({colnames}) VALUES ({placeholders})"
        cur.executemany(sql, df.itertuples(index=False, name=None))

    conn.commit()
    print(f"Loaded {len(df)} rows into {table_name} from {csv_path}")

def main():
    conn = get_conn()
    try:
        for table, path in FILES.items():
            load_table(conn, table, path)
    finally:
        conn.close()

if __name__ == "__main__":
    main()
