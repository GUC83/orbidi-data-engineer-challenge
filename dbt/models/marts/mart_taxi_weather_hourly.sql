with taxi as (
  select * from {{ ref('stg_taxi_trips') }}
),

weather as (
  select * from {{ ref('stg_weather_hourly') }}
),

joined as (
  select
    t.trip_hour_ts as hour_ts,
    t.trip_id,
    t.trip_minutes,
    t.trip_miles,
    t.pickup_community_area,
    t.dropoff_community_area,
    t.company,
    t.payment_type,

    w.temperature_2m,
    w.precipitation,
    w.rain,
    w.snowfall,
    w.wind_speed_10m,
    w.weather_code,

    case
      when w.precipitation is null then 'unknown'
      when w.precipitation = 0 then '0'
      when w.precipitation > 0 and w.precipitation <= 1 then '0-1'
      when w.precipitation > 1 and w.precipitation <= 5 then '1-5'
      else '>5'
    end as precipitation_bucket,

    case
      when w.temperature_2m is null then 'unknown'
      when w.temperature_2m < 0 then '<0'
      when w.temperature_2m >= 0 and w.temperature_2m < 10 then '0-10'
      when w.temperature_2m >= 10 and w.temperature_2m < 20 then '10-20'
      when w.temperature_2m >= 20 and w.temperature_2m < 30 then '20-30'
      else '>=30'
    end as temperature_bucket

  from taxi t
  left join weather w
    on t.trip_hour_ts = w.hour_ts
)

select
  hour_ts,
  date(hour_ts) as trip_date,
  extract(hour from hour_ts) as trip_hour,

  pickup_community_area,
  dropoff_community_area,
  company,

  precipitation_bucket,
  temperature_bucket,
  weather_code,

  avg(trip_minutes) as avg_trip_minutes,
  approx_quantiles(trip_minutes, 100)[offset(50)] as median_trip_minutes,
  count(*) as trip_count
from joined
group by 1,2,3,4,5,6,7,8,9
