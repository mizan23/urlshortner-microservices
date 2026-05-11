#!/usr/bin/env bash

set -euo pipefail

AWS_PROFILE_NAME="${AWS_PROFILE_NAME:-mizan}"
CLUSTER_NAME="${CLUSTER_NAME:-urlshortener-eks}"
AWS_REGION="${AWS_REGION:-us-east-1}"
DOCKERHUB_USER="${DOCKERHUB_USER:-mizan23}"

PUBLIC_SUBNET_A="${PUBLIC_SUBNET_A:-}"
PUBLIC_SUBNET_B="${PUBLIC_SUBNET_B:-}"

command -v aws >/dev/null
command -v kubectl >/dev/null
command -v helm >/dev/null
command -v docker >/dev/null

echo "[1/9] Verifying AWS credentials"
aws sts get-caller-identity --profile "${AWS_PROFILE_NAME}" >/dev/null

echo "[2/9] Updating kubeconfig"
aws eks update-kubeconfig --name "${CLUSTER_NAME}" --region "${AWS_REGION}" --profile "${AWS_PROFILE_NAME}"
kubectl get nodes >/dev/null

if [[ -z "${PUBLIC_SUBNET_A}" || -z "${PUBLIC_SUBNET_B}" ]]; then
  echo "Detecting public subnets for cluster VPC"
  VPC_ID="$(aws eks describe-cluster --name "${CLUSTER_NAME}" --region "${AWS_REGION}" --profile "${AWS_PROFILE_NAME}" --query 'cluster.resourcesVpcConfig.vpcId' --output text)"
  PUBLIC_SUBNETS_RAW="$(aws ec2 describe-subnets \
    --filters Name=vpc-id,Values="${VPC_ID}" Name=map-public-ip-on-launch,Values=true \
    --region "${AWS_REGION}" --profile "${AWS_PROFILE_NAME}" \
    --query 'Subnets[].SubnetId' --output text)"
  read -r -a PUBLIC_SUBNETS <<< "${PUBLIC_SUBNETS_RAW}"

  if [[ ${#PUBLIC_SUBNETS[@]} -lt 2 ]]; then
    echo "Error: could not detect at least two public subnets in VPC ${VPC_ID}."
    echo "Set PUBLIC_SUBNET_A and PUBLIC_SUBNET_B manually and re-run."
    exit 1
  fi

  PUBLIC_SUBNET_A="${PUBLIC_SUBNETS[0]}"
  PUBLIC_SUBNET_B="${PUBLIC_SUBNETS[1]}"
fi

echo "[3/9] Building and pushing images"
"$(dirname "$0")/build-and-push.sh" "${DOCKERHUB_USER}" latest

echo "[4/9] Installing ingress-nginx"
kubectl apply -f "https://raw.githubusercontent.com/kubernetes/ingress-nginx/main/deploy/static/provider/aws/deploy.yaml"
kubectl rollout status deployment/ingress-nginx-controller -n ingress-nginx --timeout=300s

echo "[5/9] Tagging public subnets and annotating NLB"
aws ec2 create-tags \
  --resources "${PUBLIC_SUBNET_A}" "${PUBLIC_SUBNET_B}" \
  --tags Key=kubernetes.io/cluster/${CLUSTER_NAME},Value=shared Key=kubernetes.io/role/elb,Value=1 \
  --region "${AWS_REGION}" --profile "${AWS_PROFILE_NAME}" >/dev/null

kubectl annotate svc ingress-nginx-controller -n ingress-nginx \
  service.beta.kubernetes.io/aws-load-balancer-scheme=internet-facing \
  service.beta.kubernetes.io/aws-load-balancer-subnets=${PUBLIC_SUBNET_A},${PUBLIC_SUBNET_B} \
  --overwrite

echo "[6/9] Installing metrics-server"
kubectl apply -f "https://github.com/kubernetes-sigs/metrics-server/releases/latest/download/components.yaml"
kubectl rollout status deployment/metrics-server -n kube-system --timeout=300s

echo "[7/9] Deploying application"
kubectl apply -k k8s
kubectl rollout status deployment/go-service -n urlshortener --timeout=300s
kubectl rollout status deployment/python-service -n urlshortener --timeout=300s
kubectl rollout status deployment/node-service -n urlshortener --timeout=300s

echo "[8/9] Installing monitoring stack"
helm repo add prometheus-community https://prometheus-community.github.io/helm-charts >/dev/null 2>&1 || true
helm repo update >/dev/null
kubectl create namespace monitoring --dry-run=client -o yaml | kubectl apply -f - >/dev/null
helm upgrade --install monitoring prometheus-community/kube-prometheus-stack \
  -n monitoring \
  --set grafana.service.type=LoadBalancer \
  --set prometheus.service.type=LoadBalancer >/dev/null

echo "[9/9] Summary"
APP_URL="http://$(kubectl get svc ingress-nginx-controller -n ingress-nginx -o jsonpath='{.status.loadBalancer.ingress[0].hostname}')"
GRAFANA_URL="http://$(kubectl get svc -n monitoring monitoring-grafana -o jsonpath='{.status.loadBalancer.ingress[0].hostname}')"
PROM_URL="http://$(kubectl get svc -n monitoring monitoring-kube-prometheus-prometheus -o jsonpath='{.status.loadBalancer.ingress[0].hostname}'):9090"
GRAFANA_PASS="$(kubectl get secret monitoring-grafana -n monitoring -o jsonpath='{.data.admin-password}' | base64 -d)"

printf 'App URL: %s\n' "${APP_URL}"
printf 'Grafana URL: %s\n' "${GRAFANA_URL}"
printf 'Prometheus URL: %s\n' "${PROM_URL}"
printf 'Grafana user/pass: admin / %s\n' "${GRAFANA_PASS}"
