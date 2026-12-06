# Troubleshooting, Logging, and Simulated Failure RCA

## 1. Logging and diagnostic commands

| Scope | Command | Purpose |
| :--- | :--- | :--- |
| Service container logs | `docker compose logs -f --tail=100 user-service` | Inspect Express startup and runtime logs |
| Nginx reverse proxy logs | `docker compose logs -f --tail=50 nginx` | Inspect HTTP status codes (`200`, `404`, `499`, `502`) and request paths |
| Container health status | `docker compose ps` | Verify Docker `HEALTHCHECK` states (`healthy` / `unhealthy`) |
| Container-to-container connectivity | `docker compose exec -T nginx wget -qO- http://user-service:3001/users` | Validate `revamp_app_net` bridge DNS and service reachability |
| Host and Linux system logs (EC2) | `sudo journalctl -u docker --no-pager -n 20`, `df -h`, `free -m`, `top` | Check host CPU, memory, disk usage, and Docker daemon health |

## 2. Simulated failure and root cause analysis

To validate alerting, reverse-proxy behavior, and host diagnostics on EC2 (`ip-172-31-46-30`), a service outage was simulated by stopping `user-service` while Prometheus, Blackbox Exporter, Nginx Exporter, and Grafana were scraping the stack.

Full captured terminal output is saved in [`evidence/simulated-failure-output.txt`](evidence/simulated-failure-output.txt).

### Incident timeline
1. **Baseline (healthy):**
   - `app-user-service-1`, `app-product-service-1`, `app-order-service-1`, and `app-nginx-1` all reported `healthy`.
   - Prometheus `probe_success{job="microservices-http"}` returned `1` for `/health`, `/api/users`, `/api/products`, and `/api/orders`.
2. **Fault injection:**
   - Stopped `user-service` on EC2 via `docker compose stop user-service`.
3. **Detection and symptoms:**
   - `curl -i --max-time 5 http://127.0.0.1:8080/api/users` timed out (`Operation timed out after 5001 milliseconds`).
   - Prometheus `probe_success` dropped to `0` for `http://nginx:80/api/users` while `/health`, `/api/products`, and `/api/orders` stayed at `1`.
   - `docker compose logs nginx` recorded `GET /api/users HTTP/1.1" 499 0` for Blackbox Exporter and `curl/7.81.0` probes, while `journalctl -u docker` logged the `containerd` `TaskDelete` event for the stopped container.
   - `df -h /` (`22%` of `20G`) and `free -m` (`448 MiB` used / `913 MiB` total) confirmed the host itself was healthy and not disk- or memory-constrained.
4. **Root cause:**
   - The `user-service` container was stopped, leaving `user-service:3001/users` unreachable behind Nginx while `product-service` and `order-service` remained operational.
5. **Resolution and verification:**
   - Restarted the container with `docker compose start user-service`.
   - `GET /api/users` returned HTTP `200`, `docker compose ps` reported `healthy`, and `probe_success` recovered to `1` across all four probes.

### Preventive measures
- `restart: unless-stopped` and Docker `HEALTHCHECK` probes are configured on all three services and Nginx in [`docker-compose.yml`](../docker-compose.yml).
- [`Jenkinsfile`](../Jenkinsfile) checks `/health`, `/api/users`, `/api/products`, and `/api/orders` after EC2 rollout and rolls back using `.env.previous` if any check fails.
