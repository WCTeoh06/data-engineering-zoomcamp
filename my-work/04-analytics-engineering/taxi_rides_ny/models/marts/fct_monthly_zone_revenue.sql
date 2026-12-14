{{ config(materialized='table') }}

select
    coalesce(pickup_zone, 'Unknown Zone')      as revenue_zone,
    date_trunc(date(pickup_datetime), month)   as revenue_month,
    service_type,

    sum(fare_amount)    as revenue_monthly_fare,
    sum(tip_amount)     as revenue_monthly_tip,
    sum(total_amount)   as revenue_monthly_total_amount,
    count(*)            as total_monthly_trips,
    avg(trip_distance)  as avg_monthly_trip_distance

from {{ ref('fct_trips') }}
group by 1, 2, 3
