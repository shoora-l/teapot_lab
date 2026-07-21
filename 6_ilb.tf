resource "google_compute_address" "internal_lb" {
  name         = "${var.service_name}-internal-lb-ip"
  region       = var.region
  address_type = "INTERNAL"
  subnetwork   = google_compute_subnetwork.gke.id
}

resource "google_compute_region_url_map" "internal_lb" {
  name            = "${var.service_name}-internal-url-map"
  region          = var.region
  default_service = google_compute_region_backend_service.teapot.id
}

resource "google_compute_region_target_https_proxy" "internal_lb" {
  name    = "${var.service_name}-internal-https-proxy"
  region  = var.region
  url_map = google_compute_region_url_map.internal_lb.id
  certificate_manager_certificates = [
    google_certificate_manager_certificate.teapot_local.id
  ]
}

resource "google_compute_forwarding_rule" "internal_lb" {
  name                  = "${var.service_name}-internal-https"
  region                = var.region
  load_balancing_scheme = "INTERNAL_MANAGED"
  ip_protocol           = "TCP"
  port_range                 = "443"

  network    = google_compute_network.producer.id
  subnetwork = google_compute_subnetwork.gke.id
  ip_address = google_compute_address.internal_lb.id
  target     = google_compute_region_target_https_proxy.internal_lb.id

}

resource "google_compute_service_attachment" "psc_ilb_service_attachment" {
  name                  = "${var.service_name}-sa"
  region                = var.region
  connection_preference = "ACCEPT_AUTOMATIC"
  enable_proxy_protocol = false
  nat_subnets           = [google_compute_subnetwork.psc_nat.name]
  target_service        = google_compute_forwarding_rule.internal_lb.id
}