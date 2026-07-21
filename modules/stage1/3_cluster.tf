resource "google_container_cluster" "main" {
  name     = "${var.service_name}-gke"
  location = var.zone

  initial_node_count       = 1
  remove_default_node_pool = false
  deletion_protection      = false

  network    = google_compute_network.producer.id
  subnetwork = google_compute_subnetwork.gke.id

  networking_mode = "VPC_NATIVE"

  ip_allocation_policy {
    cluster_secondary_range_name  = "${var.service_name}-pods"
    services_secondary_range_name = "${var.service_name}-services"
  }

  node_config {
    machine_type = "e2-small"
    disk_type    = "pd-balanced"
    disk_size_gb = 20

    oauth_scopes = [
      "https://www.googleapis.com/auth/cloud-platform",
    ]
  }
}


