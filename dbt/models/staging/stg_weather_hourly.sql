select
  hour_ts,
  date,
  hour,
  temperature_2m,
  precipitation,
  rain,
  snowfall,
  wind_speed_10m,
  weather_code,
  latitude,
  longitude,
  ingested_at
from {{ source('raw_us', 'raw_weather_hourly') }}
