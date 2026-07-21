terraform {
  backend "gcs" {
    bucket = "tfstate-0uyw"
  }
}

data "google_client_config" "current" {}
provider "google" {
  project = var.project_id
  region  = var.region
}

provider "helm" {
  kubernetes = {
    host = "https://${google_container_cluster.main.endpoint}"

    cluster_ca_certificate = base64decode(
      google_container_cluster.main.master_auth[0].cluster_ca_certificate
    )

    token = data.google_client_config.current.access_token
  }
}