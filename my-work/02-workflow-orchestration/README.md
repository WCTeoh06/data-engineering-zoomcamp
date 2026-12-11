# Module 2: Workflow Orchestration (Kestra)

## Run

```bash
cd my-work/02-workflow-orchestration
docker compose up -d      # Kestra UI: http://localhost:8090  (admin@kestra.io / Admin1234!)
docker compose down       # stop
```

Ports: Kestra 8090/8091 (8080 is used by my Airflow stack), Postgres 5432, pgAdmin 8085.
If you run the Module 1 stack too, stop it first (`docker compose down` in `my-work/01-docker-terraform`) to save memory.

Import a flow from this folder:

```bash
curl -X POST -u 'admin@kestra.io:Admin1234!' http://localhost:8090/api/v1/flows/import -F fileUpload=@flows/01_hello_world.yaml
```

## Progress

- [x] 2.1 What is orchestration / what is Kestra
- [x] 2.2 Install Kestra, concepts, run `01_hello_world`
- [x] 2.2 Orchestrate Python code (`02_python`)
- [x] 2.3 Getting-started pipeline (`03`)
- [x] 2.3 Load taxi data to Postgres (`04`)
- [x] 2.3 Scheduling and backfills (`05`)
- [x] 2.4 GCP setup + load to GCS/BigQuery (`06`–`09`)
- [x] 2.5 AI Copilot + RAG (`10`–`11`) — RAG answered with real Kestra 1.1 features; without RAG it guessed
- [x] Homework (`cohorts/2027/homework/02-workflow-orchestration`), see below

## Homework

Loaded green and yellow taxi data for 2020 and Jan–Jul 2021 into BigQuery with one backfill per taxi type on `09_gcp_taxi_scheduled` (38 runs). Row counts come from [`flows/homework_counts.yaml`](flows/homework_counts.yaml).

| # | Question | Answer |
|---|---|---|
| 1 | Uncompressed size of `yellow_tripdata_2020-12.csv` | **128.3 MiB** (134,481,400 bytes) |
| 2 | Rendered `file` for green / 2020 / 04 | **`green_tripdata_2020-04.csv`** |
| 3 | Yellow taxi rows, all of 2020 | **24,648,499** |
| 4 | Green taxi rows, all of 2020 | **1,734,051** |
| 5 | Yellow taxi rows, March 2021 | **1,925,152** |
| 6 | Schedule trigger in New York time | **`timezone: America/New_York`** |

Query used for Q3–Q5:

```sql
SELECT 'yellow' AS taxi, filename, COUNT(*) AS row_count
FROM `<project>.zoomcamp.yellow_tripdata`
WHERE filename LIKE 'yellow_tripdata_2020-%' OR filename = 'yellow_tripdata_2021-03.csv'
GROUP BY taxi, filename
UNION ALL
SELECT 'green', filename, COUNT(*)
FROM `<project>.zoomcamp.green_tripdata`
WHERE filename LIKE 'green_tripdata_2020-%'
GROUP BY 1, 2
ORDER BY 1, 2;
```

Yellow trips fell from 6.4 million in January 2020 to 238,000 in April 2020, the COVID lockdown.

## What I built

- `03`: ETL from a REST API. I changed the transform to keep only products priced over 50, and the query to show the top 5 brands with product counts.
- `04`: loads one month of taxi CSV into Postgres with a staging table and `MERGE`. Re-running the same month adds no duplicates (630,918 rows both times).
- `05`: backfilled all of green taxi 2019 into Postgres: 12 runs, 6,044,050 rows.
- `06`–`09`: the same pipeline on GCP: CSV → GCS bucket → BigQuery, plus a 12-month backfill.

## Notes

- YAML indentation breaks flows. If Kestra shows a red `!`, check the spaces first.
- A failed Python task: open Logs and scroll up. The real error is above "Command failed".
- Kestra Secrets are locked in the free version, so the GCP service-account key is stored in the KV Store as `GCP_CREDS` and the flows use `kv('GCP_CREDS')`. The key is never committed.
- Schedules are set to `disabled: true` after backfilling, because the taxi data stops at 2021.
