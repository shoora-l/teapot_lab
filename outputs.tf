output "cluster_name" {
  value = google_container_cluster.main.name
}

output ext_lb_ip {
  value = google_compute_forwarding_rule.external.ip_address
}