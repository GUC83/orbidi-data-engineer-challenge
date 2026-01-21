resource "google_bigquery_dataset" "raw" {
  dataset_id = "raw"
  location   = var.bq_location
}

resource "google_bigquery_dataset" "analytics" {
  dataset_id = "analytics"
  location   = var.bq_location
}

resource "google_bigquery_table" "raw_weather_hourly" {
  dataset_id = google_bigquery_dataset.raw.dataset_id
  table_id   = "raw_weather_hourly"

  deletion_protection = false

  time_partitioning {
    type  = "DAY"
    field = "date"
  }

  clustering = ["hour_ts"]

  schema = jsonencode([
    { name = "hour_ts", type = "TIMESTAMP", mode = "REQUIRED" },
    { name = "date", type = "DATE", mode = "REQUIRED" },
    { name = "hour", type = "INT64", mode = "NULLABLE" },

    { name = "temperature_2m", type = "FLOAT64", mode = "NULLABLE" },
    { name = "precipitation", type = "FLOAT64", mode = "NULLABLE" },
    { name = "rain", type = "FLOAT64", mode = "NULLABLE" },
    { name = "snowfall", type = "FLOAT64", mode = "NULLABLE" },
    { name = "wind_speed_10m", type = "FLOAT64", mode = "NULLABLE" },
    { name = "weather_code", type = "INT64", mode = "NULLABLE" },

    { name = "latitude", type = "FLOAT64", mode = "NULLABLE" },
    { name = "longitude", type = "FLOAT64", mode = "NULLABLE" },

    { name = "ingested_at", type = "TIMESTAMP", mode = "REQUIRED" }
  ])
}

resource "google_bigquery_dataset" "raw_us" {
  dataset_id = "raw_us"
  location   = var.bq_location_us
}

resource "google_bigquery_dataset" "analytics_us" {
  dataset_id = "analytics_us"
  location   = var.bq_location_us
}

resource "google_bigquery_table" "raw_weather_hourly_us" {
  dataset_id           = google_bigquery_dataset.raw_us.dataset_id
  table_id             = "raw_weather_hourly"
  deletion_protection  = false

  time_partitioning {
    type  = "DAY"
    field = "date"
  }

  clustering = ["hour_ts"]

  schema = google_bigquery_table.raw_weather_hourly.schema
}

