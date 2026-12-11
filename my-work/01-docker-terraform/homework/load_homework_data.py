"""Load the Module 1 homework data into Postgres.

Tables created:
  green_taxi_2025_11  - green taxi trips, November 2025 (parquet)
  taxi_zones          - zone lookup (csv)

Usage: python load_homework_data.py <parquet> <zones_csv> <postgres_url>
"""
import sys

import pandas as pd
from sqlalchemy import create_engine

parquet_file, zones_file, url = sys.argv[1], sys.argv[2], sys.argv[3]
engine = create_engine(url)

trips = pd.read_parquet(parquet_file)
trips.to_sql("green_taxi_2025_11", engine, if_exists="replace", index=False, chunksize=10000)
print("green_taxi_2025_11 rows:", len(trips))

zones = pd.read_csv(zones_file)
zones.to_sql("taxi_zones", engine, if_exists="replace", index=False)
print("taxi_zones rows:", len(zones))
