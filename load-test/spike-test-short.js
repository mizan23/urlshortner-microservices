import http from "k6/http";
import { sleep, check } from "k6";

export const options = {
  stages: [
    { duration: "30s", target: 30 },
    { duration: "1m", target: 200 },
    { duration: "1m", target: 30 },
    { duration: "30s", target: 0 }
  ],
  thresholds: {
    http_req_failed: ["rate<0.05"]
  }
};

const baseUrl = __ENV.BASE_URL;

export default function () {
  const payload = "long_url=https%3A%2F%2Fexample.com%2Fpeak-traffic-test";
  const params = {
    headers: { "Content-Type": "application/x-www-form-urlencoded" }
  };

  const createRes = http.post(`${baseUrl}/create`, payload, params);
  check(createRes, {
    "create status is 200": (r) => r.status === 200 || r.status === 201
  });

  const statsRes = http.get(`${baseUrl}/api/stats`);
  check(statsRes, {
    "stats status is 200": (r) => r.status === 200
  });

  sleep(0.5);
}
