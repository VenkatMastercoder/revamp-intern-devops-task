# Deliverables and Verification Summary

| # | Deliverable | Status | Location / Evidence |
| :--- | :--- | :--- | :--- |
| 1 | GitHub repository containing DevOps config and deployment files | Complete (`main`, `develop`, `feature/devops-implementation`) | https://github.com/codebyshankarthedev/revamp-intern-devops-task |
| 2 | Dockerfiles, Docker Compose, and Nginx reverse proxy | Complete and verified | `services/*/Dockerfile`, `docker-compose.yml`, `nginx/default.conf` |
| 3 | Jenkinsfile and pipeline execution logs | Complete and verified (`revamp-microservices-cicd`) | `Jenkinsfile`, `jenkins/`, `docs/evidence/jenkins-build-console.txt` |
| 4 | Terraform configs, plan/apply output, and AWS provisioning | Provisioned in `ap-southeast-1` (Ubuntu EC2 `i-036b3878ea3a4d4f0`, 3 ECR repos, Security Group `sg-09aa4c239a6933273`, IAM role, S3 bucket `revamp-devops-artifacts-757968054473`) | `terraform/*.tf`, `docs/evidence/terraform-validate.txt`, `docs/evidence/terraform-plan.txt`, `docs/evidence/terraform-apply.txt`, `docs/evidence/s3-bucket-evidence.txt` |
| 5 | Amazon ECR repositories with versioned images | Pushed `user-service`, `product-service`, `order-service` | `docs/evidence/ecr-images.txt` |
| 6 | Live verification of the three microservices on EC2 | Verified on `56.10.135.66:8080` and via `tests/test_smoke.py` | `tests/test_smoke.py`, `docs/evidence/ec2-deployment-evidence.txt`, `docs/evidence/simulated-failure-output.txt` |
| 7 | Prometheus configuration and Grafana dashboard screenshots | `7/7` Prometheus targets `UP` on EC2 | `monitoring/`, `docs/screenshots/ec2-prometheus-targets.png`, `docs/screenshots/ec2-grafana-dashboard.png` |
| 8 | Deployment, rollback/recovery, and troubleshooting notes | Documented with live EC2 outage and recovery logs | `docs/DEPLOYMENT_AND_ROLLBACK.md`, `docs/TROUBLESHOOTING_AND_RCA.md` |
| 9 | README with architecture, setup, deployment, and cleanup | Complete | `README.md` |
