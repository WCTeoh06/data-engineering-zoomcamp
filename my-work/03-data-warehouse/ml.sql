-- Module 3: BigQuery ML, predicting tip_amount

-- v1: June 2020, every trip with a non-zero fare. R² = 0.40
CREATE OR REPLACE TABLE `de-zoomcamp-517314.zoomcamp.yellow_tripdata_ml` AS
SELECT
  CAST(passenger_count AS FLOAT64) AS passenger_count,
  CAST(trip_distance AS FLOAT64)   AS trip_distance,
  CAST(PULocationID AS STRING)     AS PULocationID,
  CAST(DOLocationID AS STRING)     AS DOLocationID,
  CAST(payment_type AS STRING)     AS payment_type,
  CAST(fare_amount AS FLOAT64)     AS fare_amount,
  CAST(tolls_amount AS FLOAT64)    AS tolls_amount,
  CAST(tip_amount AS FLOAT64)      AS tip_amount
FROM `de-zoomcamp-517314.zoomcamp.yellow_tripdata_partitioned`
WHERE DATE(tpep_pickup_datetime) BETWEEN '2020-06-01' AND '2020-06-30'
  AND fare_amount != 0;

CREATE OR REPLACE MODEL `de-zoomcamp-517314.zoomcamp.tip_model`
OPTIONS (model_type = 'linear_reg', input_label_cols = ['tip_amount'], data_split_method = 'AUTO_SPLIT') AS
SELECT * FROM `de-zoomcamp-517314.zoomcamp.yellow_tripdata_ml`
WHERE tip_amount IS NOT NULL;

-- v2: card trips only, no refunds, tip no larger than the fare, plus hour and day of week. R² = 0.56
CREATE OR REPLACE TABLE `de-zoomcamp-517314.zoomcamp.yellow_tripdata_ml_v2` AS
SELECT
  CAST(passenger_count AS FLOAT64) AS passenger_count,
  CAST(trip_distance AS FLOAT64)   AS trip_distance,
  CAST(PULocationID AS STRING)     AS PULocationID,
  CAST(DOLocationID AS STRING)     AS DOLocationID,
  CAST(fare_amount AS FLOAT64)     AS fare_amount,
  CAST(tolls_amount AS FLOAT64)    AS tolls_amount,
  CAST(EXTRACT(HOUR FROM tpep_pickup_datetime) AS STRING)      AS pickup_hour,
  CAST(EXTRACT(DAYOFWEEK FROM tpep_pickup_datetime) AS STRING) AS pickup_day,
  CAST(tip_amount AS FLOAT64)      AS tip_amount
FROM `de-zoomcamp-517314.zoomcamp.yellow_tripdata_partitioned`
WHERE DATE(tpep_pickup_datetime) BETWEEN '2020-06-01' AND '2020-06-30'
  AND payment_type = 1
  AND fare_amount > 0
  AND tip_amount BETWEEN 0 AND fare_amount;

CREATE OR REPLACE MODEL `de-zoomcamp-517314.zoomcamp.tip_model_v2`
OPTIONS (model_type = 'linear_reg', input_label_cols = ['tip_amount'], data_split_method = 'AUTO_SPLIT') AS
SELECT * FROM `de-zoomcamp-517314.zoomcamp.yellow_tripdata_ml_v2`;

-- Predictions on typical card trips
SELECT trip_distance, fare_amount, tip_amount, ROUND(predicted_tip_amount, 2) AS predicted_tip_amount
FROM ML.PREDICT(
  MODEL `de-zoomcamp-517314.zoomcamp.tip_model_v2`,
  (SELECT * FROM `de-zoomcamp-517314.zoomcamp.yellow_tripdata_ml_v2` WHERE fare_amount BETWEEN 8 AND 60 LIMIT 10)
);
