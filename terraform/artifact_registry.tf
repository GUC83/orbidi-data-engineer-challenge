resource "google_artifact_registry_repository" "docker_repo" {
  location      = var.region
  repository_id = "orbidi-challenge"
  description   = "Docker images for Orbidi DE challenge"
  format        = "DOCKER"
}
