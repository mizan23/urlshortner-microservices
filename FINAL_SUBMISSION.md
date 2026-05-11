# Module 17 Final Submission (Single File)

## Assignment Title
Deployment of a Multi-Service URL Shortener Application Using Kubernetes and CI/CD

## Student / Environment

- Program: DevOps and Cloud Engineering
- Platform: AWS EKS
- AWS Account: `366403523501`
- Region: `us-east-1`
- Cluster: `dev-eks-cluster`
- Namespace: `urlshortener`
- Repository: `https://github.com/mizan23/urlshortner-microservices.git`

## 1) Architecture and Services

The system is deployed as microservices:

- Python service (dashboard and orchestration)
- Go service (short URL creation and redirects)
- Node.js service (metadata enrichment)
- Redis (cache and pub/sub)

Architecture documentation:

- `docs/architecture.md`

## 2) Kubernetes Deployment Artifacts

Kubernetes manifests are available in:

- `k8s/`

Includes Deployments, Services, Ingress, ConfigMap, Secret, and HPA.

## 3) CI/CD + SonarQube

CI/CD pipeline file:

- `.github/workflows/deploy.yml`

Pipeline covers build/test, SonarQube scan + quality gate, Docker push, and Kubernetes deployment.

Sonar config file:

- `sonar-project.properties`

## 4) Load Testing Summary

Latest run (Locust, live EKS ingress):

- Users: 150 concurrent
- Duration: 2 minutes
- Total requests: 12461
- Error rate: 0.00%
- Avg latency: 1.10s
- p95 latency: 2.40s
- p99 latency: 3.20s
- Throughput: 104.43 req/s

Load test files:

- `load-test/report-template.md`
- `load-test/locustfile.py`
- `load-test/hpa-locust-now.log`

## 5) Monitoring Stack

Monitoring implemented with Prometheus and Grafana.

- `monitoring/monitoring-stack-notes.md`
- `docs/deployment-evidence.md`

## 6) Screenshot Evidence (Included)

Screenshots captured in assignment workspace:

- `../pods.png`
- `../loadtest.png`
- `../load-test.png`
- `../graphana.png`
- `../promethus.png`
- `../sonar.png`
- `../issues.png`
- `../Screenshot 2026-05-11 133919.png`
- `../Screenshot 2026-05-11 134020.png`
- `../Screenshot 2026-05-11 134029.png`
- `../Screenshot 2026-05-11 134103.png`
- `../Screenshot 2026-05-11 134234.png`
- `../Screenshot 2026-05-11 134313.png`

## 7) Conclusion

This submission fulfills the assignment requirements for Kubernetes deployment, autoscaling under load, CI/CD automation, SonarQube quality checks, monitoring/observability, and evidence-backed documentation.
