# Deployment, Rollback, and Cleanup

## 1. Infrastructure provisioning (Terraform)

```bash
cd terraform
cp terraform.tfvars.example terraform.tfvars   # set allowed_ssh_cidr and allowed_admin_cidr to <YOUR_IP>/32
terraform init
terraform fmt -check -recursive
terraform validate
terraform plan -out=tfplan
terraform apply tfplan
```

Provisioned AWS resources:
- 1 Ubuntu 22.04 LTS EC2 instance (`t3.micro`, encrypted `gp3` root volume; `user_data` installs Docker, Compose v2, AWS CLI v2, and creates `/home/ubuntu/app`)
- 3 Amazon ECR repositories (`user-service`, `product-service`, `order-service`) with `scan_on_push = true` and lifecycle rules
- IAM role and instance profile (`revamp-intern-devops-ec2-ecr-role` with `AmazonEC2ContainerRegistryReadOnly`) so EC2 pulls from ECR without static keys
- Security group allowing HTTP on `8080` and restricting SSH (`22`) and monitoring (`3000`, `9090`) to approved CIDRs
- Optional AWS Budget alert (`create_budget_alert = true`)

## 2. CI/CD deployment (`Jenkinsfile`)

Pipeline stages: `Checkout -> Validate -> Build -> Tag -> Test -> Push to ECR -> Deploy to EC2 -> Verify`.

1. Feature branches and pull requests run `Checkout` through `Test` (`PUSH_TO_ECR=false`, `DEPLOY_TO_EC2=false`).
2. Deployments from `main` accept `AWS_ACCOUNT_ID`, `EC2_HOST`, `PUSH_TO_ECR=true`, and `DEPLOY_TO_EC2=true`, using Jenkins SSH credential `ec2-ssh-key`.
3. EC2 authenticates to ECR with its IAM instance role (`aws ecr get-login-password`), pulls `${IMAGE_TAG}`, and runs `docker compose up -d --no-build --wait --remove-orphans`.

## 3. Rollback and recovery

- Before updating `.env`, `Jenkinsfile` backs up `/home/ubuntu/app/.env` to `.env.previous`.
- If `docker compose up -d --no-build --wait` fails health checks, the pipeline restores `.env.previous` and restarts the previous containers.
- Manual rollback on EC2:
  ```bash
  cd ~/app
  cp .env.previous .env
  aws ecr get-login-password --region ap-southeast-1 | docker login --username AWS --password-stdin <ACCOUNT_ID>.dkr.ecr.ap-southeast-1.amazonaws.com
  docker compose pull
  docker compose up -d --no-build --wait
  ```

## 4. Safe resource cleanup

```bash
cd terraform
terraform destroy
```
`force_delete = true` is set on the ECR repositories so `terraform destroy` removes them cleanly.
