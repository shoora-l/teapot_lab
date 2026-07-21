output ilb_ip {
    value = google_compute_address.internal_lb.address
}

output "extlb_ip" {
  value = google_compute_forwarding_rule.external.ip_address
}

output "consumer_vpc" {
  value = google_compute_network.consumer.id
}

output "consumer_subnet" {
  value = google_compute_subnetwork.consumer.id
}