# Troubleshooting, Logging, and Simulated Failure RCA

## 1. Logging & Diagnostic Commands

| Scope | Command | Purpose |
| :--- | :--- | :--- |
| Service container logs | `docker compose logs -f --tail=100 user-service` | Inspect Express startup and runtime logs |
| Nginx reverse proxy logs | `docker compose logs -f --tail=50 nginx` | Inspect HTTP status codes (`200`, `404`, `499`, `502`) and request paths |
| Container health status | `docker compose ps` | Verify Docker `HEALTHCHECK` states (`healthy` / `unhealthy`) |
| Container-to-container connectivity | `docker compose exec -T nginx wget -qO- http://user-service:3001/users` | Validate `revamp_app_net` bridge DNS and service reachability |
| Host & Linux system logs (EC2) | `journalctl -u docker --since "1 hour ago"`, `df -h`, `free -m`, `top` | Check host CPU, memory, disk usage, and Docker daemon health |

---

## 2. Simulated Failure & Root Cause Analysis (RCA)

To validate monitoring and troubleshooting (Task Section 07), a live service outage was simulated by stopping `user-service` while Prometheus, Blackbox Exporter, Nginx Exporter, and Grafana were scraping the stack.

Full captured command output is saved in [`evidence/simulated-failure-output.txt`](evidence/simulated-failure-output.txt).

### Incident Timeline & Observed Evidence
1. **Baseline (Healthy):**
   - `user-service`, `product-service`, `order-service`, and `nginx` all reported `healthy`.
   - Prometheus `probe_success{job="microservices-http"}` returned `1` for `/health`, `/api/users`, `/api/products`, and `/api/orders`.
2. **Fault Injection:**
   - Executed `docker compose stop user-service`.
3. **Detection & Symptoms:**
   - Client request `GET http://127.0.0.1:8089/api/users` failed (`The operation has timed out.`).
   - Prometheus query `probe_success` dropped to **`0`** for `http://nginx:80/api/users` while `/health`, `/api/products`, and `/api/orders` remained `1`.
   - Grafana's HTTP Probe Latency panel recorded a latency spike and Service Availability flagged `/api/users` down.
   - Nginx logs recorded `GET /api/users HTTP/1.1" 499 0` from Blackbox Exporter and PowerShell client timeouts against the stopped upstream container.
4. **Root Cause:**
   - The `user-service` container was stopped, leaving its endpoint (`user-service:3001/users`) unreachable behind Nginx while `product-service` and `order-service` remained unaffected.
5. **Resolution & Verification:**
   - Executed `docker compose start user-service`.
   - `GET http://127.0.0.1:8089/api/users` returned **HTTP `200`** and `probe_success` recovered to **`1`** across all four endpoints.

### Preventive Actions
- `restart: unless-stopped` and `HEALTHCHECK` probes are configured on all three services and Nginx in [`docker-compose.yml`](../docker-compose.yml).
- [`Jenkinsfile`](../Jenkinsfile) automatically verifies `/health`, `/api/users`, `/api/products`, and `/api/orders` after EC2 rollout and restores `.env.previous` if health checks fail.
