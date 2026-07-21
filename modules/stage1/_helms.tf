
resource "helm_release" "ingress_nginx" {
  name       = "ingress-nginx"
  repository = "https://kubernetes.github.io/ingress-nginx"
  chart      = "ingress-nginx"
  version    = "4.15.1"

  namespace        = "ingress-nginx"
  create_namespace = true

  set = [
    {
      name  = "controller.service.enabled"
      value = "false"
    },
    {
      name  = "controller.publishService.enabled"
      value = "false"
    }
  ]
}



resource "helm_release" "teapot" {
  name             = var.service_name
  chart            = "${path.module}/../../helm/teapot"
  namespace        = "teapot"
  create_namespace = true

  atomic  = true
  wait    = true
  timeout = 600
  depends_on = [ helm_release.ingress_nginx ]
}