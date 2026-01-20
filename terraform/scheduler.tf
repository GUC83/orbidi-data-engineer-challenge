resource "google_cloud_scheduler_job" "weather_daily" {
  name        = "weather-ingestion-daily"
  description = "Run weather ingestor daily (yesterday)"
  schedule    = "0 7 * * *" # 07:00 UTC (ajustable)
  time_zone   = "UTC"
  region      = var.region

  http_target {
    http_method = "POST"
    uri         = "https://${var.region}-run.googleapis.com/apis/run.googleapis.com/v1/namespaces/${var.project_id}/jobs/${google_cloud_run_v2_job.weather_ingestor.name}:run"

    oauth_token {
      service_account_email = google_service_account.weather_sa.email
    }
  }
}