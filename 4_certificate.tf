resource "tls_private_key" "teapot" {
  algorithm = "RSA"
  rsa_bits  = 2048
}

resource "tls_self_signed_cert" "teapot" {
  private_key_pem = tls_private_key.teapot.private_key_pem

  subject {
    common_name  = var.domain
    organization = "Teapot Lab"
  }

  dns_names = [
    var.domain
  ]

  validity_period_hours = 24 * 30

  allowed_uses = [
    "digital_signature",
    "key_encipherment",
    "server_auth",
  ]
}

resource "google_certificate_manager_certificate" "teapot_local" {
  name     = "${var.service_name}-local-cert"
  location = var.region

  self_managed {
    pem_certificate = tls_self_signed_cert.teapot.cert_pem
    pem_private_key = tls_private_key.teapot.private_key_pem
  }
}