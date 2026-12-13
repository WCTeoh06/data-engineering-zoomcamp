-- Module 3: partitioning, clustering and columnar storage
-- Source table: zoomcamp.yellow_tripdata (loaded by the Module 2 Kestra flows)

-- Partitioned copy
CREATE OR REPLACE TABLE `de-zoomcamp-517314.zoomcamp.yellow_tripdata_partitioned`
PARTITION BY DATE(tpep_pickup_datetime) AS
SELECT * FROM `de-zoomcamp-517314.zoomcamp.yellow_tripdata`;

-- Non-partitioned copy, for comparison
CREATE OR REPLACE TABLE `de-zoomcamp-517314.zoomcamp.yellow_tripdata_non_partitioned` AS
SELECT * FROM `de-zoomcamp-517314.zoomcamp.yellow_tripdata`;

-- Partitioned and clustered copy
CREATE OR REPLACE TABLE `de-zoomcamp-517314.zoomcamp.yellow_tripdata_partitioned_clustered`
PARTITION BY DATE(tpep_pickup_datetime)
CLUSTER BY VendorID AS
SELECT * FROM `de-zoomcamp-517314.zoomcamp.yellow_tripdata`;

-- Partitioning: 411.23 MB on the non-partitioned table, 5.62 MB on the partitioned one
SELECT DISTINCT VendorID
FROM `de-zoomcamp-517314.zoomcamp.yellow_tripdata_non_partitioned`
WHERE DATE(tpep_pickup_datetime) BETWEEN '2020-06-01' AND '2020-06-30';

-- Clustering: 411.23 MB partitioned only, 306.39 MB partitioned and clustered
SELECT COUNT(*)
FROM `de-zoomcamp-517314.zoomcamp.yellow_tripdata_partitioned_clustered`
WHERE DATE(tpep_pickup_datetime) BETWEEN '2020-01-01' AND '2021-07-31'
  AND VendorID = '1';

-- Columnar storage: 8.88 GB for all columns, 108.73 MB for one
SELECT * FROM `de-zoomcamp-517314.zoomcamp.yellow_tripdata_partitioned`;
SELECT VendorID FROM `de-zoomcamp-517314.zoomcamp.yellow_tripdata_partitioned`;
