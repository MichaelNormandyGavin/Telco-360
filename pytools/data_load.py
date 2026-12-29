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
filename = 'Projects.csv'

conn = sc.connect(
    account = "MIZNBXF-AAB37554",
    user = "MICHAEL_DBT",
    authenticator = 'SNOWFLAKE_JWT',
    private_key_file = r"C:\Users\Michael\Documents\Snowflake\keys\rsa_key.p8",
    private_key_file_pwd = os.environ["DBT_PRIVATE_KEY_PASSPHRASE"],
    role = role,
    warehouse = warehouse,
    database = database,
    schema = schema
)

df = pd.read_csv(OUTPUT_DIR / filename)
cur = conn.cursor()

cur.execute("TRUNCATE TABLE {}.{}.{}".format(database, schema, table))
conn.write_pandas(df, table, database=database, schema=schema)

cur.close()