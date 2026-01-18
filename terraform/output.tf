output "project_id" {
  value = var.project_id
}

output "datasets" {
  value = [
    google_bigquery_dataset.raw.dataset_id,
    google_bigquery_dataset.analytics.dataset_id
  ]
}
