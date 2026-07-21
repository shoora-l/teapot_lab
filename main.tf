module "stage1" {
  source = "./modules/stage1"
  service_name = var.service_name
  region = var.region
  zone = var.zone
  domain = var.domain
}


output "cluster_connect" {
  value = "gcloud container clusters get-credentials ${module.stage1.cluster_name} --zone ${var.zone} --project ${var.project_id}"
}



#auth to cluster 

# helm repo add ingress-nginx https://kubernetes.github.io/ingress-nginx
# helm repo update

# helm upgrade --install ingress-nginx ingress-nginx/ingress-nginx \
#   --namespace ingress-nginx \
#   --create-namespace \
#   --version 4.15.1 \
#   --set controller.service.enabled=false \
#   --set controller.publishService.enabled=false

#kubectl apply -f workload-service.yaml
#then uncomment module stage2


module "stage2" {
  source = "./modules/stage2"
  neg_name = "neg-teapot-lab"
  zone = var.zone
  region = var.region
  service_name = var.service_name
  lb_certificate_id = module.stage1.lb_certificate_id
  lb_subnetwork_id = module.stage1.lb_subnetwork_id
  producer_vpc_id = module.stage1.producer_vpc_id
  psc_nat_subnet = module.stage1.nat_subnet_name
}



output "ilb_ip" {
  value = module.stage2.ilb_ip
}

output "extlb_ip" {
  value = module.stage2.extlb_ip
}