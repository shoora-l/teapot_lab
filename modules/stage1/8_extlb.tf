

resource "google_compute_region_backend_service" "psc_teapot" {
  name                  = "${var.service_name}-external-backend"
  region                = var.region
  protocol              = "HTTPS"
  load_balancing_scheme = "EXTERNAL_MANAGED"
  timeout_sec           = 30

  backend {
    group = google_compute_region_network_endpoint_group.psc_teapot.id
    capacity_scaler = 1.0    
  }
}

resource "google_compute_region_url_map" "external" {
  name            = "${var.service_name}-external-url-map"
  region          = var.region
  default_service = google_compute_region_backend_service.psc_teapot.id
  host_rule {
    hosts        = ["*"]
    path_matcher = "rewrite-all"
  }

  path_matcher {
    name            = "rewrite-all"
    default_service = google_compute_region_backend_service.psc_teapot.id

    route_rules {
      priority = 1
      service  = google_compute_region_backend_service.psc_teapot.id


      match_rules {
        regex_match = "/.*"
      }

      
      route_action {
        url_rewrite {
          path_prefix_rewrite  = "/status/418"
        }
      }
    }
  }  
}

resource "google_compute_region_target_https_proxy" "external" {
  name    = "${var.service_name}-external-https-proxy"
  region  = var.region
  url_map = google_compute_region_url_map.external.id

  certificate_manager_certificates = [
    google_certificate_manager_certificate.teapot_local.id
  ]
  
}

resource "google_compute_address" "external" {
  name         = "${var.service_name}-external-ip"
  region       = var.region
  address_type = "EXTERNAL"
  network_tier = "STANDARD"
}

resource "google_compute_forwarding_rule" "external" {
  name                  = "${var.service_name}-external-https"
  region                = var.region
  load_balancing_scheme = "EXTERNAL_MANAGED"
  network_tier          = "STANDARD"
  ip_protocol           = "TCP"
  port_range            = "443"

  network    = google_compute_network.consumer.id
  ip_address = google_compute_address.external.id
  target     = google_compute_region_target_https_proxy.external.id

}


