# Module 1 homework: Docker, SQL and Terraform

Data: green taxi trips for November 2025 (46,912 rows) and the taxi zone lookup (265 zones), loaded into Postgres with [`load_homework_data.py`](load_homework_data.py). The queries are in [`homework.sql`](homework.sql).

| # | Question | Answer |
|---|---|---|
| 1 | pip version in `python:3.13` | **26.2.2** (run after the cohort; at cohort time it was 25.3) |
| 2 | Host and port pgAdmin uses for Postgres | **`db:5432`** or **`postgres:5432`** |
| 3 | Trips of 1 mile or less | **8,007** |
| 4 | Pickup day with the longest trip (under 100 miles) | **2025-11-14** (88.03 miles) |
| 5 | Pickup zone with the largest `total_amount` on 2025-11-18 | **East Harlem North** ($9,281.92) |
| 6 | Drop-off zone with the largest tip from East Harlem North | **Yorkville West** ($81.89) |
| 7 | Terraform workflow | **`terraform init`, `terraform apply -auto-approve`, `terraform destroy`** |

## How

Q1:

```bash
docker run --rm --entrypoint bash python:3.13 -c "pip --version"
```

Q2: pgAdmin and Postgres share the Compose network, so pgAdmin uses the service name (`db`) or container name (`postgres`) and the port inside the container (`5432`). `5433` is only the port on the host.

Q3–Q6: load the data, then run the SQL.

```bash
python load_homework_data.py green_tripdata_2025-11.parquet taxi_zone_lookup.csv \
  postgresql+psycopg2://root:root@localhost:5432/ny_taxi
psql -U root -d ny_taxi -f homework.sql
```
