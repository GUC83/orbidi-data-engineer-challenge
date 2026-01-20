resource "google_service_account" "weather_sa" {
  account_id   = "weather-ingestor-sa"
  display_name = "Weather ingestor service account"
}

resource "google_project_iam_member" "weather_sa_bigquery" {
  project = var.project_id
  role    = "roles/bigquery.dataEditor"
  member  = "serviceAccount:${google_service_account.weather_sa.email}"
}

resource "google_project_iam_member" "weather_sa_jobuser" {
  project = var.project_id
  role    = "roles/bigquery.jobUser"
  member  = "serviceAccount:${google_service_account.weather_sa.email}"
}

resource "google_project_iam_member" "weather_sa_artifact" {
  project = var.project_id
  role    = "roles/artifactregistry.reader"
  member  = "serviceAccount:${google_service_account.weather_sa.email}"
}
