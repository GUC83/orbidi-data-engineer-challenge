with source as (

  select
    unique_key as trip_id,
    trip_start_timestamp,
    trip_seconds,
    trip_miles,
    pickup_community_area,
    dropoff_community_area,
    company,
    payment_type
  from {{ source('raw_us', 'taxi_trips_2023') }}

),

clean as (

  select
    trip_id,
    trip_start_timestamp,
    timestamp_trunc(trip_start_timestamp, hour) as trip_hour_ts,

    trip_seconds,
    safe_divide(trip_seconds, 60.0) as trip_minutes,

    trip_miles,
    pickup_community_area,
    dropoff_community_area,
    company,
    payment_type
  from source
  where trip_seconds is not null
    and trip_seconds > 0

)

select * from clean
