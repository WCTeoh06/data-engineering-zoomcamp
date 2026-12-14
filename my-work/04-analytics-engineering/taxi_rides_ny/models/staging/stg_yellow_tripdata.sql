with source as (
    select * from {{ source('raw', 'yellow_tripdata') }}
)

select
    -- ids
    cast(VendorID as integer)       as vendor_id,
    cast(RatecodeID as integer)     as rate_code_id,
    cast(PULocationID as integer)   as pickup_location_id,
    cast(DOLocationID as integer)   as dropoff_location_id,

    -- times
    cast(tpep_pickup_datetime as timestamp)  as pickup_datetime,
    cast(tpep_dropoff_datetime as timestamp) as dropoff_datetime,

    -- trip
    cast(passenger_count as integer) as passenger_count,
    cast(trip_distance as numeric)   as trip_distance,

    -- money
    cast(fare_amount as numeric)  as fare_amount,
    cast(tip_amount as numeric)   as tip_amount,
    cast(total_amount as numeric) as total_amount,
    cast(payment_type as integer) as payment_type

from source
-- homework uses 2019-2020 only; filename column is added by the Kestra loader
where VendorID is not null and filename not like '%2021%'
