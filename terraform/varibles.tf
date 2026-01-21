variable "project_id" {
  description = "GCP project id"
  type        = string
}

variable "region" {
  description = "GCP region"
  type        = string
  default     = "europe-west1"
}

variable "bq_location" {
  description = "BigQuery dataset location"
  type        = string
  default     = "EU"
}
variable "bq_location_us" {
  description = "BigQuery dataset location for US resources"
  type        = string
  default     = "US"
}

