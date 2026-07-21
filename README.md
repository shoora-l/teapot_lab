# PSC Lab

This Terraform lab creates a GKE workload accessible through an external HTTPS load balancer, via psc and internal HTTPS load balancer in producer network.

## Architecture

### Producer

* Producer VPC
* Zonal GKE cluster
* Application deployment and ClusterIP Service
* NGINX Ingress routing to the application
* Standalone GKE NEG containing the ingress controller endpoints
* Regional internal HTTPS load balancer pointing to the NEG
* PSC service attachment publishing the internal load balancer

### Consumer

* Consumer VPC
* PSC NEG connected to the producer service attachment
* Regional external HTTPS load balancer pointing to the PSC NEG

```text
Client
  -> Regional external HTTPS load balancer
  -> PSC NEG
  -> PSC service attachment
  -> Regional internal HTTPS load balancer
  -> GKE standalone NEG
  -> NGINX Ingress
  -> ClusterIP Service
  -> Application Pod
```

## Prerequisites

* Terraform
* Google Cloud CLI
* A Google Cloud project
* Application Default Credentials configured:

```bash
gcloud auth application-default login
```

The following APIs must be enabled:

```text
certificatemanager.googleapis.com
compute.googleapis.com
container.googleapis.com
```


## Variables

| Variable       | Description                                                                                                                                                      |
| -------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `service_name` | Base name used for resources. Must be 2–21 characters, contain only lowercase letters, digits, and hyphens, start with a letter, and end with a letter or digit. |
| `region`       | GCP region used for regional resources.                                                                                                                          |
| `zone`         | GCP zone used for the zonal GKE cluster and zonal NEG.                                                                                                           |
| `domain`       | Domain used by the HTTPS load balancers and certificate.                                                                                                         |
| `project_id`   | GCP project where the lab is deployed.                                                                                                                           |

Example `terraform.tfvars`:

```hcl
service_name = "teapot-lab"
region       = "europe-west1"
zone         = "europe-west1-b"
domain       = "teapot.example.com"
project_id   = "my-project"
```

## Deployment

Initialize Terraform:

```bash
terraform init
```

Review the changes:

```bash
terraform plan
```

Create the lab:

```bash
terraform apply
```

Destroy the lab:

```bash
terraform destroy
```
