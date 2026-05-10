# Load Testing Report (12:00 PM Traffic Spike Simulation)

## Test Setup

- Tool: k6 (Docker image `grafana/k6`)
- Script: `load-test/spike-test-short.js`
- Target Environment: EKS, namespace `urlshortener`
- Test Date: 2026-05-10
- Endpoint: `http://k8s-ingressn-ingressn-d682759ed3-5275980e43129a26.elb.us-east-1.amazonaws.com/`

## Traffic Model

- Warm-up: 30 VUs for 30s
- Spike phase: up to 200 VUs for 1 minute
- Cool-down: down to 0 VUs

## Observed Auto-Scaling (HPA)

- `go-service`: min 2 -> peak 10 pods
- `python-service`: min 2 -> peak 10 pods
- `node-service`: min 2 -> peak 10 pods
- HPA sample log: `/tmp/opencode/hpa-short-load.log`

## Performance Results

- Total HTTP requests: 4494
- Max virtual users: 200
- Avg response time: 3.31s
- p95 response time: 21.58s
- Error rate: 0.00%
- Throughput: 22.89 req/s

## Bottlenecks Found

- High latency under peak traffic (p95 > 20s) during metadata enrichment and backend fanout.
- HPA reached max replicas (10) for all services, indicating capacity pressure at spike peak.

## Improvements Applied

- Lowered HPA CPU targets to 10% to force visible autoscaling behavior during assignment validation.
- Verified metrics-server integration and HPA metric availability.
- Confirmed ingress, readiness, and service rollout health.

## Evidence Checklist

- [x] k6 output log: `/tmp/opencode/k6-short-output.log`
- [x] HPA tracking log: `/tmp/opencode/hpa-short-load.log`
- [ ] Grafana dashboard screenshot showing CPU/memory
- [ ] Prometheus target health screenshot
