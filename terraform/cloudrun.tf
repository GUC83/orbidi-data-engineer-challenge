resource "google_cloud_run_v2_job" "weather_ingestor" {
  name     = "weather-ingestor"
  location = var.region

  template {
    template {
      service_account = google_service_account.weather_sa.email

      containers {
     
        image = "europe-west1-docker.pkg.dev/${var.project_id}/${google_artifact_registry_repository.docker_repo.repository_id}/weather-ingestor:latest"

        env {
          name  = "GCP_PROJECT_ID"
          value = var.project_id
        }
        env {
          name  = "BQ_DATASET"
          value = "raw"
        }
        env {
          name  = "BQ_TABLE"
          value = "raw_weather_hourly"
        }
        env {
          name  = "HIST_START"
          value = "2023-01-01"
        }
        env {
          name  = "TZ"
          value = "America/Chicago"
        }
      }
    }
  }

  lifecycle {
    ignore_changes = [
      template[0].template[0].containers[0].image
    ]
  }
}
