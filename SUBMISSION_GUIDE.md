# Submission Guide (Module 17)

## What is Included

1. Architecture diagram and flow: `docs/architecture.md`
2. Kubernetes deployment files:
   - Deployments/Services/Ingress/HPA/ConfigMap/Secret in `k8s/`
3. CI/CD pipeline: `.github/workflows/deploy.yml`
4. SonarQube config: `sonar-project.properties`
5. Load test assets:
   - Script: `load-test/spike-test.js`
   - Report template: `load-test/report-template.md`
6. Monitoring setup notes: `monitoring/monitoring-stack-notes.md`

## Steps to Finalize Before Submission

1. Replace `YOUR_DOCKERHUB_USERNAME` image namespace placeholders.
2. Set GitHub secrets:
   - `DOCKERHUB_USERNAME`
   - `DOCKERHUB_TOKEN`
   - `SONAR_TOKEN`
   - `SONAR_HOST_URL`
   - `KUBE_CONFIG_DATA` (base64 kubeconfig)
3. Run load test and fill `load-test/report-template.md` with real metrics.
4. Capture screenshots listed in `docs/screenshots-required.md`.
5. Push everything to your GitHub repository.
