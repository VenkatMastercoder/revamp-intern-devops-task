output "ec2_public_ip" {
  description = "Public IP address of the EC2 host"
  value       = aws_instance.app_host.public_ip
}

output "ecr_repository_urls" {
  description = "URLs of the three ECR repositories"
  value       = { for k, repo in aws_ecr_repository.microservices : k => repo.repository_url }
}
