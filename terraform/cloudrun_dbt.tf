resource "google_cloud_run_v2_job" "dbt_runner" {
  name     = "dbt-runner"
  location = var.region

  template {
    template {
      service_account = google_service_account.dbt_runner.email

      containers {
        image = "europe-west1-docker.pkg.dev/${var.project_id}/orbidi-challenge/dbt-runner:latest"

        env {
          name  = "GCP_PROJECT_ID"
          value = var.project_id
        }
        env {
          name  = "BQ_LOCATION"
          value = var.bq_location
        }
        env {
          name  = "BQ_DATASET"
          value = "analytics"
        }
      }

      timeout = "1800s"
      max_retries = 1
    }
  }

  lifecycle {
    ignore_changes = [
      template[0].template[0].containers[0].image
    ]
  }
}