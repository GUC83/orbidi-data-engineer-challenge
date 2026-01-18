resource "google_bigquery_dataset" "raw" {
  dataset_id = "raw"
  location   = var.bq_location
}

resource "google_bigquery_dataset" "analytics" {
  dataset_id = "analytics"
  location   = var.bq_location
}
