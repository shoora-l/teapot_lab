module "stage1" {
  source = "./modules/stage1"
  service_name = var.service_name
  region = var.region
  zone = var.zone
  domain = var.domain
}

#kubectl apply -f workload-service.yaml
#then uncomment module stage2


# module "stage2" {
#   source = "./modules/stage2"
#   neg_name = "neg-teapot-lab"
#   zone = var.zone
#   region = var.region
#   service_name = var.service_name
#   lb_certificate_id = module.stage1.lb_certificate_id
#   lb_subnetwork_id = module.stage1.lb_subnetwork_id
#   producer_vpc_id = module.stage1.producer_vpc_id
#   psc_nat_subnet = module.stage1.nat_subnet_name
# }


