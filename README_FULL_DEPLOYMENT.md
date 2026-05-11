# Full Deployment Guide (From Zero)

This guide shows how to deploy the project when nothing exists yet: infrastructure, cluster addons, and application.

## 1) Prerequisites

Install and verify these tools on your machine:

- AWS CLI v2
- Terraform >= 1.5
- kubectl
- Helm
- Docker

Quick check:

```bash
aws --version
terraform version
kubectl version --client
helm version
docker --version
```

## 2) Configure AWS Access

Configure AWS profile (example profile used in this repo is `mizan`):

```bash
aws configure --profile mizan
aws sts get-caller-identity --profile mizan
```

If you use SSO:

```bash
aws configure sso
aws sso login
```

## 3) Create EKS Infrastructure with Terraform

Go to terraform folder:

```bash
cd /home/mizan/ostad/module_17/urlshortner-microservices/terraform
```

Create tfvars file:

```bash
cp terraform.tfvars.example terraform.tfvars
```

Edit `terraform.tfvars` as needed (cluster name, region, instance size, profile).

Deploy infra:

```bash
terraform init
terraform plan
terraform apply
```

Important:

- If Terraform fails with `VpcLimitExceeded`, you must either:
  - delete unused VPCs, or
  - request AWS VPC quota increase, or
  - reuse an existing EKS cluster and skip Terraform creation.

## 4) Export Environment Variables (Optional)

If you want custom values for rebuild:

```bash
export AWS_PROFILE_NAME=mizan
export CLUSTER_NAME=dev-eks-cluster
export AWS_REGION=us-east-1
export DOCKERHUB_USER=mizan23
```

If you created a fresh cluster with Terraform, set `CLUSTER_NAME` to that cluster output.

## 5) Run One-Command Rebuild/Deployment

Go to project root and run:

```bash
cd /home/mizan/ostad/module_17/urlshortner-microservices
./scripts/rebuild.sh
```

This script does all of the following:

1. Verifies AWS auth and kube access
2. Builds and pushes Docker images
3. Installs ingress-nginx
4. Tags public subnets and configures internet-facing NLB
5. Installs metrics-server
6. Applies app manifests (`k8s/`)
7. Installs Prometheus + Grafana (`kube-prometheus-stack`)
8. Prints final URLs and Grafana password

## 6) Validate Deployment

Run these checks:

```bash
kubectl get nodes
kubectl get pods -n urlshortener
kubectl get svc -n urlshortener
kubectl get ingress -n urlshortener
kubectl get hpa -n urlshortener
kubectl top pods -n urlshortener

kubectl get pods -n monitoring
kubectl get svc -n monitoring
```

Open app URL shown by script summary.

## 7) Run Load Test (Assignment Evidence)

Run short spike test:

```bash
docker run --rm -i -v "$PWD/load-test:/scripts" grafana/k6 run \
  -e BASE_URL="http://<INGRESS_LB_DNS>" /scripts/spike-test-short.js
```

Optional long spike test:

```bash
docker run --rm -i -v "$PWD/load-test:/scripts" grafana/k6 run \
  -e BASE_URL="http://<INGRESS_LB_DNS>" /scripts/spike-test.js
```

## 8) SonarQube (Assignment Requirement)

Two options:

### Option A: GitHub Actions + Sonar (recommended)

Set GitHub repo secrets:

- `DOCKERHUB_USERNAME`
- `DOCKERHUB_TOKEN`
- `SONAR_TOKEN`
- `SONAR_HOST_URL`
- `KUBE_CONFIG_DATA` (base64 kubeconfig)

Then push to `main` and use workflow:

- `.github/workflows/deploy.yml`

### Option B: Local SonarQube

```bash
docker run -d --name sonarqube-local -p 9000:9000 sonarqube:community
```

Wait until status is `UP`:

```bash
curl http://localhost:9000/api/system/status
```

## 9) Screenshots to Capture for Submission

Capture at minimum:

- `kubectl get pods -n urlshortener`
- `kubectl get hpa -n urlshortener -w` during load test
- Grafana dashboard (CPU/Memory/requests)
- Prometheus targets page
- SonarQube quality gate page
- App homepage from ingress URL

## 10) Destroy Everything (Cleanup)

Delete app resources (optional):

```bash
kubectl delete -k k8s
```

Delete monitoring stack:

```bash
helm uninstall monitoring -n monitoring
kubectl delete namespace monitoring
```

Destroy infrastructure:

```bash
cd /home/mizan/ostad/module_17/urlshortner-microservices/terraform
terraform destroy
```

## Troubleshooting

- Ingress DNS not resolving yet: wait 2-10 minutes for AWS LB DNS propagation.
- Ingress points to private IPs: ensure public subnet tags include `kubernetes.io/role/elb=1`.
- `kubectl top` fails: reinstall metrics-server and wait for rollout.
- Terraform VPC limit error: free unused VPCs or reuse existing cluster.
