# Module 3: Data warehouse (BigQuery)

Project `de-zoomcamp-517314`, dataset `zoomcamp`, region `asia-southeast1`. The yellow taxi table for 2020 – Jul 2021 comes from the Module 2 Kestra pipeline.

## Progress

- [x] Data warehouse, OLTP vs OLAP
- [x] Partitioning
- [x] Clustering
- [x] Best practices and columnar storage
- [x] Machine learning in BigQuery
- [x] Homework

## What I measured

| Test | Data read |
|---|---|
| June 2020, non-partitioned table | 411.23 MB |
| June 2020, partitioned by pickup date | 5.62 MB (73× less) |
| VendorID 1, 2020 – Jul 2021, partitioned only | 411.23 MB |
| Same query, partitioned and clustered by VendorID | 306.39 MB (25% less; the estimate before running still said 411 MB) |
| `SELECT *` on the partitioned table | 8.88 GB |
| `SELECT VendorID` on the same table | 108.73 MB (82× less) |

The Module 2 flows already create `yellow_tripdata` partitioned by `DATE(tpep_pickup_datetime)`, so the comparison needs a separate non-partitioned copy.

See [`partition_cluster.sql`](partition_cluster.sql).

## BigQuery ML: predicting the tip

| Model | Data | R² |
|---|---|---|
| `tip_model` | June 2020, all trips with a non-zero fare | 0.40 |
| `tip_model_v2` | June 2020, card trips only, no refunds, tip ≤ fare, plus pickup hour and day of week | 0.56 |

Cleaning the data and adding two features did more than any change of model would have. Cash tips are recorded as 0 in this dataset, which is why v1 struggled. Refund rows (negative fares) produced negative predicted tips.

See [`ml.sql`](ml.sql).

## Homework

Data: yellow taxi trips for January – June 2024 (6 parquet files), uploaded to `gs://de-zoomcamp-517314-kestra/`.

| # | Question | Answer |
|---|---|---|
| 1 | Records in the 2024 data | **20,332,093** |
| 2 | Estimated bytes for `COUNT(DISTINCT PULocationID)` | **0 MB for the external table, 155.12 MB for the regular table** |
| 3 | Why 2 columns cost more than 1 | **BigQuery is columnar and only scans the columns requested** |
| 4 | Records with `fare_amount = 0` | **8,333** |
| 5 | Best strategy for filtering on dropoff time and ordering by VendorID | **Partition by `tpep_dropoff_datetime`, cluster on `VendorID`** |
| 6 | Estimated bytes, 1–15 March 2024 | **310.24 MB non-partitioned, 26.84 MB partitioned** |
| 7 | Where external table data is stored | **GCP bucket** |
| 8 | Always cluster? | **False** |
| 9 | Bytes estimated for `SELECT COUNT(*)` | **0 B: the row count comes from table metadata** |

See [`homework.sql`](homework.sql).

## Notes

- Querying the external table first failed with `storage.objects.get` denied: the account only had **Owner (Legacy)**. Granting it **Storage Object Viewer** fixed it after about two minutes.
- The estimate for an external table is 0 MB because BigQuery cannot see inside the files in advance. It is not free when it runs.
