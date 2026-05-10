# Terraform EKS Deployment

This folder provisions AWS networking and an EKS cluster for the URL shortener project.

## Prerequisites

- Terraform >= 1.5
- AWS CLI configured (profile: `mizan` by default)
- kubectl installed

## Deploy Infrastructure

```bash
cd terraform
cp terraform.tfvars.example terraform.tfvars
terraform init
terraform plan
terraform apply
```

## Configure kubectl

```bash
aws eks update-kubeconfig --name urlshortener-eks --region us-east-1 --profile mizan
kubectl get nodes
```

## Deploy Application

From repo root:

```bash
./scripts/build-and-push.sh <dockerhub-username> latest
sed -i "s|YOUR_DOCKERHUB_USERNAME|<dockerhub-username>|g" k8s/*-deployment.yaml
./scripts/deploy-eks.sh mizan urlshortener-eks us-east-1
```

## Destroy Infrastructure

```bash
cd terraform
terraform destroy
```
