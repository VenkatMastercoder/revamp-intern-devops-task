variable "aws_region" {
  description = "AWS region to deploy resources"
  type        = string
  default     = "ap-south-1"
}

variable "project_name" {
  description = "Prefix for resource naming"
  type        = string
  default     = "revamp-microservices"
}

variable "instance_type" {
  description = "EC2 instance size"
  type        = string
  default     = "t3.medium"
}

variable "key_name" {
  description = "Existing AWS EC2 key pair name"
  type        = string
  default     = "revamp-devops-key"
}

variable "allowed_admin_cidr" {
  description = "Your public IP in CIDR format (x.x.x.x/32) for SSH, Prometheus, and Grafana"
  type        = string
}

variable "services" {
  description = "List of microservice ECR repositories"
  type        = list(string)
  default     = ["user-service", "product-service", "order-service"]
}
