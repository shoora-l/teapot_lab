terraform {
  backend "gcs" {
    bucket = "tfstate-0uyw"
  }
}


provider "google" {
  project = var.project_id
  region  = var.region
}

