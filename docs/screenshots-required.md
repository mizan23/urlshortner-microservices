# Required Screenshot Checklist

Take and include these screenshots in your final submission:

- Kubernetes Dashboard/Lens showing all running pods in `urlshortener` namespace.
- HPA scaling in action (`kubectl get hpa -n urlshortener -w`).
- SonarQube project analysis and quality gate status.
- Grafana dashboard (CPU/memory/requests) during peak load.
- Pod status and metrics (`kubectl top pods -n urlshortener`).
