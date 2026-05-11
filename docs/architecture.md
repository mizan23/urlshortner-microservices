# Architecture Diagram and Flow

```mermaid
flowchart LR
    U[User Browser] -->|HTTPS| ING[NGINX Ingress]
    ING --> PY[Python Service]
    PY --> GO[Go Service]
    PY --> ND[Node Service]
    GO --> RD[(Redis)]
    RD --> PY

    subgraph K8S["Kubernetes Cluster (urlshortener namespace)"]
      PY
      GO
      ND
      RD
      HPA1[HPA: Python]
      HPA2[HPA: Go]
      HPA3[HPA: Node]
      HPA1 -. scales .-> PY
      HPA2 -. scales .-> GO
      HPA3 -. scales .-> ND
    end

    GH[GitHub Actions] -->|Build/Test/Sonar| DH[(Docker Hub)]
    GH -->|kubectl apply| K8S
    PM[Prometheus] --> GF[Grafana]
    K8S --> PM
```

## Communication

- Python orchestrates URL creation and metadata enrichment.
- Go handles redirect traffic and event publishing.
- Node fetches metadata and stores metadata records.
- Redis is used for cache and pub/sub click events.
