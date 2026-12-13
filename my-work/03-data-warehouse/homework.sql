-- Module 3 homework: yellow taxi data, January – June 2024
-- Files: gs://de-zoomcamp-517314-kestra/yellow_tripdata_2024-0[1-6].parquet

-- Setup: external table (data stays in GCS) and regular table (copy in BigQuery, not partitioned or clustered)
CREATE OR REPLACE EXTERNAL TABLE `de-zoomcamp-517314.zoomcamp.yellow_2024_external`
OPTIONS (
  format = 'PARQUET',
  uris = ['gs://de-zoomcamp-517314-kestra/yellow_tripdata_2024-*.parquet']
);

CREATE OR REPLACE TABLE `de-zoomcamp-517314.zoomcamp.yellow_2024` AS
SELECT * FROM `de-zoomcamp-517314.zoomcamp.yellow_2024_external`;

-- Q1. 20,332,093
SELECT COUNT(*) FROM `de-zoomcamp-517314.zoomcamp.yellow_2024`;

-- Q2. Estimated: 0 MB on the external table, 155.12 MB on the regular table
SELECT COUNT(DISTINCT PULocationID) FROM `de-zoomcamp-517314.zoomcamp.yellow_2024_external`;
SELECT COUNT(DISTINCT PULocationID) FROM `de-zoomcamp-517314.zoomcamp.yellow_2024`;

-- Q3. One column reads fewer bytes than two (columnar storage)
SELECT PULocationID FROM `de-zoomcamp-517314.zoomcamp.yellow_2024`;
SELECT PULocationID, DOLocationID FROM `de-zoomcamp-517314.zoomcamp.yellow_2024`;

-- Q4. 8,333
SELECT COUNT(*)
FROM `de-zoomcamp-517314.zoomcamp.yellow_2024`
WHERE fare_amount = 0;

-- Q5. Partition by dropoff date, cluster on VendorID
CREATE OR REPLACE TABLE `de-zoomcamp-517314.zoomcamp.yellow_2024_partitioned_clustered`
PARTITION BY DATE(tpep_dropoff_datetime)
CLUSTER BY VendorID AS
SELECT * FROM `de-zoomcamp-517314.zoomcamp.yellow_2024`;

-- Q6. Estimated: 310.24 MB on the regular table, 26.84 MB on the partitioned one
SELECT DISTINCT VendorID
FROM `de-zoomcamp-517314.zoomcamp.yellow_2024`
WHERE tpep_dropoff_datetime BETWEEN '2024-03-01' AND '2024-03-15 23:59:59';

SELECT DISTINCT VendorID
FROM `de-zoomcamp-517314.zoomcamp.yellow_2024_partitioned_clustered`
WHERE tpep_dropoff_datetime BETWEEN '2024-03-01' AND '2024-03-15 23:59:59';

-- Q9. Estimated 0 B: the row count is read from table metadata
SELECT COUNT(*) FROM `de-zoomcamp-517314.zoomcamp.yellow_2024`;
