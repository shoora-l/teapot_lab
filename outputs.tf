output "cluster_connect" {
  value = "gcloud container clusters get-credentials ${module.stage1.cluster_name} --zone ${var.zone} --project ${var.project_id}"
}

output "ilb_ip" {
  value = module.stage2.ilb_ip
}

output "extlb_ip" {
  value = module.stage2.extlb_ip
}