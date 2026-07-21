# Teapot PSC Lab

This repository creates a two-VPC GCP lab that publishes a GKE workload through Private Service Connect.

## Architecture

### Producer

The producer side contains:

* Producer VPC
* Zonal GKE cluster
* `go-httpbin` deployment
* ClusterIP Service pointing to the deployment
* NGINX Ingress routing to the ClusterIP Service
* Standalone NEG containing the NGINX ingress controller endpoints
* Regional internal HTTPS load balancer pointing to the NEG
* PSC service attachment publishing the internal load balancer

### Consumer

The consumer side contains:

* Consumer VPC
* PSC NEG connected to the producer service attachment
* Regional external HTTPS load balancer pointing to the PSC NEG
* URL-map rewrite sending all requests to `/status/418`

### Traffic flow

```text
Client
  -> Regional external HTTPS load balancer
  -> PSC NEG
  -> PSC service attachment
  -> Regional internal HTTPS load balancer
  -> GKE standalone NEG
  -> NGINX Ingress
  -> ClusterIP Service
  -> go-httpbin
```

## Variables

| Variable       | Description                                                                                                                                                                  | Example                |
| -------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ---------------------- |
| `service_name` | Base name used for resources. Must be between 2 and 21 characters, contain only lowercase letters, digits, and hyphens, start with a letter, and end with a letter or digit. | `"teapot-lab"`         |
| `region`       | GCP region used for regional resources.                                                                                                                                      | `"europe-west1"`       |
| `zone`         | GCP zone used for the zonal GKE cluster and standalone NEG.                                                                                                                  | `"europe-west1-b"`     |
| `domain`       | Domain used by the HTTPS load balancers and certificate.                                                                                                                     | `"teapot.example.com"` |
| `project_id`   | GCP project where the lab is deployed.                                                                                                                                       | `"my-project"`         |

Example `terraform.tfvars`:

```hcl
service_name = "teapot-lab"
region       = "europe-west1"
zone         = "europe-west1-b"
domain       = "teapot.example.com"
project_id   = "my-project"
```

## Outputs

| Output            | Description                                                     | Command                                 |
| ----------------- | --------------------------------------------------------------- | --------------------------------------- |
| `cluster_connect` | Command used to authenticate `kubectl` against the GKE cluster. | `terraform output -raw cluster_connect` |
| `ilb_ip`          | Internal IP address of the producer HTTPS load balancer.        | `terraform output -raw ilb_ip`          |
| `extlb_ip`        | External IP address of the consumer HTTPS load balancer.        | `terraform output -raw extlb_ip`        |

Example `cluster_connect` output:

```bash
gcloud container clusters get-credentials CLUSTER_NAME \
  --zone ZONE \
  --project PROJECT_ID
```

## Deployment

### 1. Create the base infrastructure

Leave only the `stage1` module enabled.

```bash
terraform init
terraform apply
```

### 2. Connect to the cluster

Run the command returned by:

```bash
terraform output -raw cluster_connect
```

### 3. Install ingress-nginx

```bash
helm repo add ingress-nginx https://kubernetes.github.io/ingress-nginx
helm repo update

helm upgrade --install ingress-nginx ingress-nginx/ingress-nginx \
  --namespace ingress-nginx \
  --create-namespace \
  --version 4.15.1 \
  --set controller.service.enabled=false \
  --set controller.publishService.enabled=false
```

The ingress controller does not create its own Kubernetes load balancer. It is reached through the standalone GKE NEG created by the workload manifest.

### 4. Deploy the workload

```bash
kubectl apply -f workload-service-ingress.yaml
```

Confirm that the workload, Services, and Ingress exist:

```bash
kubectl get pods,svc,ingress -A
```

Confirm that the NEG has been created and populated:

```bash
gcloud compute network-endpoint-groups list \
  --project=PROJECT_ID
```

```bash
gcloud compute network-endpoint-groups list-network-endpoints neg-teapot-lab \
  --project=PROJECT_ID \
  --zone=ZONE
```

### 5. Create the load balancers and PSC resources

Enable the `stage2` module and its outputs.

```bash
terraform init
terraform apply
```

## Testing

Get the external load balancer IP:

```bash
terraform output -raw extlb_ip
```

Test the external HTTPS load balancer before updating DNS:

```bash
curl -vk \
  --resolve DOMAIN:443:EXTLB_IP \
  https://DOMAIN/
```

The external load balancer rewrites the request path to `/status/418`. The request should reach the `go-httpbin` workload and return:

```text
HTTP/1.1 418 I'm a teapot
```
