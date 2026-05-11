# Load Testing Report (12:00 PM Traffic Spike Simulation)

## Test Setup

- Tool: Locust (headless CLI)
- Script: `load-test/locustfile.py`
- Target Environment: EKS, namespace `urlshortener`
- Test Date: 2026-05-11
- Endpoint: `http://k8s-ingressn-ingressn-d682759ed3-5275980e43129a26.elb.us-east-1.amazonaws.com/`

## Traffic Model

- Ramp-up: 150 users at spawn rate 25 users/s
- Spike phase: sustained 150 concurrent users
- Run time: 2 minutes (headless test)

## Observed Auto-Scaling (HPA)

- `go-service`: min 2 -> observed 2 replicas during this run
- `python-service`: min 2 -> observed 10 replicas during this run
- `node-service`: min 2 -> observed 2 replicas during this run
- HPA sample log: `load-test/hpa-locust.log`

## Performance Results

- Total HTTP requests: 11044
- Max concurrent users: 150
- Avg response time: 1.24s
- p95 response time: 3.00s
- Error rate: 0.00%
- Throughput: 92.94 req/s

## Bottlenecks Found

- Tail latency spikes remain under burst (max observed ~13.6s).
- Python service stayed above HPA target CPU (around 18-22% with target 10%), indicating persistent pressure on the dashboard path.

## Improvements Applied

- Verified HPA metric visibility and scaling behavior capture in a live EKS run.
- Isolated load to the main user-facing endpoint `/` to avoid invalid-path noise.
- Confirmed ingress, readiness, and service rollout health before and after load.

## Evidence Checklist

- [x] Locust output summary (captured from CLI run on 2026-05-11)
- [x] HPA tracking log: `load-test/hpa-locust.log`
- [ ] Grafana dashboard screenshot showing CPU/memory
- [ ] Prometheus target health screenshot
