# Monitoring Stack Setup

This project uses Prometheus + Grafana for observability.

## Recommended Installation

Use Helm (kube-prometheus-stack):

```bash
helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
helm repo update
kubectl create namespace monitoring
helm install monitoring prometheus-community/kube-prometheus-stack -n monitoring
```

## What to Track

- Pod CPU and memory usage for all services.
- HPA scaling events and target utilization.
- Pod restart count and readiness status.
- Request latency and error rate from ingress.

## Useful Commands

```bash
kubectl get pods -n monitoring
kubectl get hpa -n urlshortener -w
kubectl top pods -n urlshortener
```
