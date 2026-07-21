#PRODUCER SIDE

resource "google_compute_network" "producer" {
  name                    = "${var.service_name}-producer-vpc"
  auto_create_subnetworks = false


}

resource "google_compute_subnetwork" "gke" {
  name          = "${var.service_name}-gke-subnet"
  region        = var.region
  network       = google_compute_network.producer.id
  ip_cidr_range = "10.10.0.0/20"

  secondary_ip_range {
    range_name    = "${var.service_name}-pods"
    ip_cidr_range = "10.20.0.0/16"
  }

  secondary_ip_range {
    range_name    = "${var.service_name}-services"
    ip_cidr_range = "10.30.0.0/20"
  }
}

resource "google_compute_subnetwork" "proxy_only" {
  name          = "${var.service_name}-proxy-only"
  region        = var.region
  network       = google_compute_network.producer.id
  ip_cidr_range = "10.40.0.0/23"
  purpose       = "REGIONAL_MANAGED_PROXY"
  role          = "ACTIVE"
}


resource "google_compute_subnetwork" "psc_nat" {
  name          = "${var.service_name}-psc-nat"
  region        = var.region
  network       = google_compute_network.producer.id
  ip_cidr_range = "10.50.0.0/24"
  purpose       = "PRIVATE_SERVICE_CONNECT"
}




resource "google_compute_firewall" "allow_internal_gke_subnet" {
  name    = "${var.service_name}-allow-internal-gke"
  network = google_compute_network.producer.id

  direction = "INGRESS"
  priority  = 1000

  source_ranges = [
    google_compute_subnetwork.gke.ip_cidr_range,
    google_compute_subnetwork.proxy_only.ip_cidr_range
  ]

  allow {
    protocol = "all"
  }
}


resource "google_compute_firewall" "allow_internal_lb_backends" {
  name    = "${var.service_name}-allow-internal-lb-backends"
  network = google_compute_network.producer.id

  direction = "INGRESS"

  source_ranges = [
    "35.191.0.0/16",
    "130.211.0.0/22",
    google_compute_subnetwork.proxy_only.ip_cidr_range,
    google_compute_subnetwork.psc_nat.ip_cidr_range
    
  ]

  allow {
    protocol = "tcp"
    ports    = ["80","8080"]
  }
}