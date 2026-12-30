import os
from pathlib import Path
import pandas as pd
import snowflake.connector as sc
from snowflake.connector.pandas_tools import write_pandas

OUTPUT_DIR = Path("data/generated/")

warehouse = "T360_LOAD_WH"
database = "T360_RAW"
schema = "DATA"
table = "PROJECTS"
role = "DATA_LOADER"
filename = 'projects.csv'

conn = sc.connect(
    account = "MIZNBXF-AAB37554",
    user = "MICHAEL_LOADER",
    authenticator = 'SNOWFLAKE_JWT',
    private_key_file = r"C:\Users\Michael\Documents\Snowflake\keys\loader_key.p8",
    private_key_file_pwd = os.environ["PRIVATE_KEY_PASSPHRASE"],
    role = role,
    warehouse = warehouse,
    database = database,
    schema = schema
)

df = pd.read_csv(OUTPUT_DIR / filename)
cur = conn.cursor()

try:
    cur.execute(f"TRUNCATE TABLE {database}.{schema}.{table}")
    success, nchunks, nrows, _ = write_pandas(conn, df, table, database=database, schema=schema)
    print(f"Loaded {nrows} rows into {table}")
finally:
    cur.close()
    conn.close()