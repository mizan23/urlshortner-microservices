#!/usr/bin/env bash

set -euo pipefail

if [[ $# -lt 2 ]]; then
  echo "Usage: $0 <aws-profile> <cluster-name> [region]"
  exit 1
fi

AWS_PROFILE_NAME="$1"
CLUSTER_NAME="$2"
REGION="${3:-us-east-1}"

echo "Updating kubeconfig for ${CLUSTER_NAME}"
aws eks update-kubeconfig --name "${CLUSTER_NAME}" --region "${REGION}" --profile "${AWS_PROFILE_NAME}"

echo "Installing metrics-server (for HPA)"
kubectl apply -f "https://github.com/kubernetes-sigs/metrics-server/releases/latest/download/components.yaml"

echo "Installing NGINX ingress controller"
kubectl apply -f "https://raw.githubusercontent.com/kubernetes/ingress-nginx/main/deploy/static/provider/aws/deploy.yaml"

echo "Applying application manifests"
kubectl apply -k k8s

echo "Waiting for deployments"
kubectl rollout status deployment/go-service -n urlshortener --timeout=240s
kubectl rollout status deployment/python-service -n urlshortener --timeout=240s
kubectl rollout status deployment/node-service -n urlshortener --timeout=240s

echo "Deployment status"
kubectl get pods -n urlshortener
kubectl get svc -n urlshortener
kubectl get ingress -n urlshortener
kubectl get hpa -n urlshortener
