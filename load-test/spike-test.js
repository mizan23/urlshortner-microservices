import http from "k6/http";
import { sleep, check } from "k6";

export const options = {
  stages: [
    { duration: "1m", target: 10 },
    { duration: "2m", target: 80 },
    { duration: "2m", target: 150 },
    { duration: "2m", target: 20 },
    { duration: "1m", target: 0 }
  ],
  thresholds: {
    http_req_failed: ["rate<0.05"],
    http_req_duration: ["p(95)<1200"]
  }
};

const baseUrl = __ENV.BASE_URL || "http://urlshortener.local";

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

  sleep(1);
}
