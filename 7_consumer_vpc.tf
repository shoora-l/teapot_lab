#CONSUMER SIDE
resource "google_compute_network" "consumer" {
  name                    = "${var.service_name}-consumer-vpc"
  auto_create_subnetworks = false

  
}

resource "google_compute_subnetwork" "consumer" {
  name          = "${var.service_name}-consumer-subnet"
  region        = var.region
  network       = google_compute_network.consumer.id
  ip_cidr_range = "10.60.0.0/24"
}

resource "google_compute_subnetwork" "external_proxy_only" {
  name          = "${var.service_name}-external-proxy-only"
  region        = var.region
  network       = google_compute_network.consumer.id
  ip_cidr_range = "10.70.0.0/23"
  purpose       = "REGIONAL_MANAGED_PROXY"
  role          = "ACTIVE"
}


resource "google_compute_region_network_endpoint_group" "psc_teapot" {
  name                  = "${var.service_name}-psc-neg"
  region                = var.region
  network_endpoint_type = "PRIVATE_SERVICE_CONNECT"

  network    = google_compute_network.consumer.id
  subnetwork = google_compute_subnetwork.consumer.id

  psc_target_service = google_compute_service_attachment.psc_ilb_service_attachment.id
}