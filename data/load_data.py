import pandas as pd
from sqlalchemy import create_engine

#Retail Database ETL Loader

# 1 Load CSV with consistent encoding
df = pd.read_csv('Online_Retail.csv', encoding='latin1')

# 2 Standardize all column names to lowercase (for PostgreSQL compatibility)
df.columns = df.columns.str.strip().str.lower()

# 3 Remove rows missing key information
df.dropna(subset=['customerid', 'description'], inplace=True)

# 4 Convert datatypes
df['invoicedate'] = pd.to_datetime(df['invoicedate'], errors='coerce')

# 5 Connect to PostgreSQL (edit credentials below)
engine = create_engine('postgresql+psycopg2://postgres:Your_Password@localhost/retail_db')

# 6 Load into staging table (auto-create or replace)
df.to_sql('staging_retail', engine, if_exists='replace', index=False)

print("Data loaded into staging_retail successfully with lowercase columns.")
print(f"Total rows loaded: {len(df)}")
print(f"Columns: {list(df.columns)}")
