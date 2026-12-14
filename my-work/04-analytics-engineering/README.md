# Module 4: Analytics Engineering with dbt

Built in **dbt Cloud** (Studio) on **BigQuery** (project `de-zoomcamp-517314`, raw data in dataset `zoomcamp`, dev models in `dbt_tweicheng`).
The files in [`taxi_rides_ny/`](taxi_rides_ny/) are a copy of the dbt Cloud project.

## What I built

```
green_tripdata   -> stg_green_tripdata  ┐
                                        ├-> fct_trips -> fct_monthly_zone_revenue
yellow_tripdata  -> stg_yellow_tripdata ┘       ^
taxi_zone_lookup (seed) -> dim_zones -----------┘
fhv_tripdata     -> stg_fhv_tripdata
```

- **Sources**: raw tables loaded by Kestra (Module 2), declared in `sources.yml`
- **Staging** (views): rename columns, fix types, drop null vendors, keep 2019-2020 only
- **Seed**: `taxi_zone_lookup.csv` -> `dim_zones`
- **Marts** (tables): `fct_trips` (green + yellow, deduplicated, zone names joined) and `fct_monthly_zone_revenue`
- **Tests**: `unique`, `not_null`, `relationships`, `accepted_values` (5 tests, all pass)
- **Commands used**: `dbt run --select`, `dbt seed`, `dbt test`, `dbt build`, `dbt docs generate`

FHV 2019 data was loaded into GCS with the Kestra flow [`12_gcp_fhv.yaml`](../02-workflow-orchestration/flows/12_gcp_fhv.yaml),
then turned into BigQuery tables `fhv_tripdata_ext` (external) and `fhv_tripdata`.

## Homework answers

| Q | Question | Answer | My result |
|---|---|---|---|
| 1 | `dbt run --select int_trips_unioned` builds | `int_trips_unioned` only | `+model` would add upstream, `model+` downstream |
| 2 | New value `6` in `accepted_values` test | Test fails, non-zero exit code | |
| 3 | Rows in `fct_monthly_zone_revenue` | 15,421 | 15,415 |
| 4 | Top Green zone by revenue in 2020 | East Harlem North | |
| 5 | Green trips in October 2019 | 384,624 | 384,624 |
| 6 | Rows in `stg_fhv_tripdata` | 43,244,693 | 43,244,693 |

### Queries

```sql
-- Q3
SELECT COUNT(*) FROM `de-zoomcamp-517314.dbt_tweicheng.fct_monthly_zone_revenue`;

-- Q4
SELECT revenue_zone, SUM(revenue_monthly_total_amount) AS total
FROM `de-zoomcamp-517314.dbt_tweicheng.fct_monthly_zone_revenue`
WHERE service_type = 'Green' AND EXTRACT(YEAR FROM revenue_month) = 2020
GROUP BY revenue_zone ORDER BY total DESC LIMIT 1;

-- Q5
SELECT SUM(total_monthly_trips)
FROM `de-zoomcamp-517314.dbt_tweicheng.fct_monthly_zone_revenue`
WHERE service_type = 'Green' AND revenue_month = '2019-10-01';

-- Q6
SELECT COUNT(*) FROM `de-zoomcamp-517314.dbt_tweicheng.stg_fhv_tripdata`;
```

## Lessons learned

- Delete dbt's `models/example` folder: its demo tests error when the demo models are never built.
- Newer dbt wants `data_tests:` and test settings under `arguments:`.
- Build a table from an external table only **after** all files are uploaded (my first FHV table missed 17M rows).
- Q3 is off by 6 rows because the Kestra loader deduplicates slightly differently from the course loader.
