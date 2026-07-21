data "google_compute_network_endpoint_group" "teapot" {
  name = "neg-teapot-lab"
  zone = var.zone
  depends_on = [ helm_release.teapot ]
}

resource "google_compute_region_health_check" "teapot" {
  name   = "${var.service_name}-health-check"
  region = var.region

  http_health_check {
    port         = 80
    request_path = "/status/200"
  }
}

resource "google_compute_region_backend_service" "teapot" {
  name                  = "${var.service_name}-backend"
  region                = var.region
  protocol              = "HTTP"
  load_balancing_scheme = "INTERNAL_MANAGED"
  timeout_sec           = 30

  health_checks = [
    google_compute_region_health_check.teapot.id
  ]

  backend {
    group = data.google_compute_network_endpoint_group.teapot.id

    balancing_mode        = "RATE"
    max_rate_per_endpoint = 100
    capacity_scaler       = 1.0
  }
}