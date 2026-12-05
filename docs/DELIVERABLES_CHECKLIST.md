# Expected Deliverables Checklist (Task Section 09)

| # | Deliverable | Status | Evidence / File |
| :--- | :--- | :--- | :--- |
| 1 | GitHub repository URL containing DevOps configuration & deployment files | Completed & forked (`main`, `develop`, `feature/devops-implementation`) | https://github.com/codebyshankarthedev/revamp-intern-devops-task |
| 2 | Dockerfiles, Docker Compose configuration & Nginx configuration | Completed & verified live | `services/*/Dockerfile`, `docker-compose.yml`, `nginx/default.conf` |
| 3 | Jenkinsfile and evidence of successful pipeline execution | Completed & verified (`revamp-jenkins`) | `Jenkinsfile`, `jenkins/`, `docs/evidence/jenkins-build-console.txt` |
| 4 | Terraform files, plan output & infrastructure deployment evidence | Validated (`terraform validate` passed); ECR + IAM applied in AWS `757968054473`; EC2/SG blocked by account payment-card verification (`OptInRequired`) | `terraform/*.tf`, `docs/evidence/terraform-validate.txt` |
| 5 | Amazon ECR repositories with versioned images | Created & pushed (`user-service`, `product-service`, `order-service`) in `757968054473` | `docs/evidence/ecr-images.txt` |
| 6 | Evidence of the three services running (and EC2 target) | Verified locally via Docker Compose + Nginx + `tests/test_smoke.py` (`5/5` passed); EC2 live run pending AWS card verification | `tests/test_smoke.py`, `docs/evidence/simulated-failure-output.txt` |
| 7 | Prometheus configuration and Grafana dashboard screenshots | Completed & verified live (`7/7` Prometheus targets `UP`) | `monitoring/`, `docs/screenshots/prometheus-targets.png`, `docs/screenshots/grafana-dashboard.png` |
| 8 | Deployment, rollback/recovery and troubleshooting notes | Completed with live failure/recovery RCA | `docs/DEPLOYMENT_AND_ROLLBACK.md`, `docs/TROUBLESHOOTING_AND_RCA.md` |
| 9 | README documenting prerequisites, architecture, deployment steps & cleanup | Completed | `README.md` |
