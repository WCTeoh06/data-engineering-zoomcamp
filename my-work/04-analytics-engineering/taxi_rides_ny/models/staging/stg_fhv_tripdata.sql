select
    dispatching_base_num,
    cast(pickup_datetime as timestamp)       as pickup_datetime,
    cast(dropOff_datetime as timestamp)      as dropoff_datetime,
    safe_cast(PUlocationID as integer)       as pickup_location_id,
    safe_cast(DOlocationID as integer)       as dropoff_location_id,
    SR_Flag                                  as sr_flag,
    Affiliated_base_number                   as affiliated_base_number
from {{ source('raw', 'fhv_tripdata') }}
where dispatching_base_num is not null
