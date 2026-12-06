# Expected Deliverables Checklist (Task Section 09)

| # | Deliverable | Status | Evidence / File |
| :--- | :--- | :--- | :--- |
| 1 | GitHub repository URL containing DevOps configuration & deployment files | Completed & forked (`main`, `develop`, `feature/devops-implementation`) | https://github.com/codebyshankarthedev/revamp-intern-devops-task |
| 2 | Dockerfiles, Docker Compose configuration & Nginx configuration | Completed & verified live | `services/*/Dockerfile`, `docker-compose.yml`, `nginx/default.conf` |
| 3 | Jenkinsfile and evidence of successful pipeline execution | Completed & verified (`revamp-jenkins`) | `Jenkinsfile`, `jenkins/`, `docs/evidence/jenkins-build-console.txt` |
| 4 | Terraform files, plan output & infrastructure deployment evidence | Completed & provisioned in AWS `757968054473` (Ubuntu EC2 `i-036b3878ea3a4d4f0`, 3 ECR repos, Security Group `sg-09aa4c239a6933273`, IAM role, S3 bucket `revamp-devops-artifacts-757968054473`) | `terraform/*.tf`, `docs/evidence/terraform-validate.txt`, `docs/evidence/terraform-plan.txt`, `docs/evidence/terraform-apply.txt`, `docs/evidence/s3-bucket-evidence.txt` |
| 5 | Amazon ECR repositories with versioned images | Created & pushed (`user-service`, `product-service`, `order-service`) in `757968054473` | `docs/evidence/ecr-images.txt` |
| 6 | Evidence of the three services running (and EC2 target) | Completed & verified live on EC2 `56.10.135.66:8080` + locally via Docker Compose + `tests/test_smoke.py` (`5/5` passed) | `tests/test_smoke.py`, `docs/evidence/ec2-deployment-evidence.txt`, `docs/evidence/simulated-failure-output.txt` |
| 7 | Prometheus configuration and Grafana dashboard screenshots | Completed & verified live on EC2 (`7/7` Prometheus targets `UP`) & locally | `monitoring/`, `docs/screenshots/ec2-prometheus-targets.png`, `docs/screenshots/ec2-grafana-dashboard.png`, `docs/screenshots/prometheus-targets.png`, `docs/screenshots/grafana-dashboard.png` |
| 8 | Deployment, rollback/recovery and troubleshooting notes | Completed with live failure/recovery RCA | `docs/DEPLOYMENT_AND_ROLLBACK.md`, `docs/TROUBLESHOOTING_AND_RCA.md` |
| 9 | README documenting prerequisites, architecture, deployment steps & cleanup | Completed | `README.md` |
