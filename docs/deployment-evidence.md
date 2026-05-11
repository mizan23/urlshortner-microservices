# Deployment and Validation Evidence

## Environment

- AWS Account: `366403523501`
- Region: `us-east-1`
- Cluster: `dev-eks-cluster`
- Namespace: `urlshortener`

## Application Access

- Public ingress URL:
  - `http://k8s-ingressn-ingressn-d682759ed3-5275980e43129a26.elb.us-east-1.amazonaws.com/`
- Ingress status: class `nginx`, host `*`, internet-facing NLB.

## Workload Health

- Deployments rolled out successfully:
  - `go-service`
  - `python-service`
  - `node-service`
  - `redis`
- Pod, service, ingress, and HPA checks completed via `kubectl`.

## Monitoring Stack

- Helm release: `monitoring` in namespace `monitoring`
- Grafana URL:
  - `http://a28ca779003b84d2d89341571ccc97e0-1955819784.us-east-1.elb.amazonaws.com`
- Prometheus URL:
  - `http://a129316b1dcb94a70b2d87bddd8554e9-2136838553.us-east-1.elb.amazonaws.com:9090`
- Grafana login:
  - Username: `admin`
  - Password: `WmlXl07UwcDKWG8QDZWLf9EryltL2adAeZJRivFr`

## Load Testing Evidence

- Latest assignment run (2026-05-11, Locust headless):
  - HPA log: `load-test/hpa-locust.log`
  - Traffic: `150` concurrent users for `2m`
  - Total requests: `11044`
  - Error rate: `0.00%`
  - Avg latency: `1.24s`
  - p95 latency: `3.00s`
  - Throughput: `92.94 req/s`
  - HPA observed replicas during run: `go=2`, `python=10`, `node=2`

## SonarQube Status

- Local SonarQube started in Docker container `sonarqube-local` on `http://localhost:9000`.
- Current API status: `STARTING` (service not yet ready for full scan at capture time).
- Project config is already present in `sonar-project.properties` and CI gate is wired in `.github/workflows/deploy.yml`.

## Remaining Manual Artifacts for Submission

- Screenshot: Kubernetes dashboard/Lens with running pods.
- Screenshot: HPA scaling during load.
- Screenshot: Grafana dashboard charts under load.
- Screenshot: SonarQube quality gate report (after service reaches `UP` and scan runs).
