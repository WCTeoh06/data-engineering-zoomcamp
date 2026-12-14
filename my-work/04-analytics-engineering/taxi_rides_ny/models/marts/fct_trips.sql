{{ config(materialized='table') }}

with green as (
    select *, 'Green' as service_type from {{ ref('stg_green_tripdata') }}
),
yellow as (
    select *, 'Yellow' as service_type from {{ ref('stg_yellow_tripdata') }}
),
trips as (
    select * from green
    union all
    select * from yellow
),
deduped as (
    select * from trips
    qualify row_number() over (
        partition by vendor_id, pickup_datetime, pickup_location_id, service_type
        order by dropoff_datetime
    ) = 1
)

select
    deduped.*,
    pz.borough as pickup_borough,
    pz.zone    as pickup_zone,
    dz.borough as dropoff_borough,
    dz.zone    as dropoff_zone
from deduped
left join {{ ref('dim_zones') }} pz on deduped.pickup_location_id  = pz.location_id
left join {{ ref('dim_zones') }} dz on deduped.dropoff_location_id = dz.location_id
