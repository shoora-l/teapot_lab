output "cluster_endpoint" {
  value = google_container_cluster.main.endpoint
}

output "cluster_ca_certificate" {
  value = google_container_cluster.main.master_auth[0].cluster_ca_certificate
}

output "cluster_name" {
  value = google_container_cluster.main.name
}

output "nat_subnet_name" {
  value = google_compute_subnetwork.psc_nat.name
}

output "lb_certificate_id" {
  value = google_certificate_manager_certificate.teapot_local.id
}

output "producer_vpc_id" {
  value = google_compute_network.producer.id
}

output "producer_subnetwork_id" {
  value = google_compute_subnetwork.gke.id
}

output "lb_subnetwork_id" {
  value = google_compute_subnetwork.gke.id
}

