output "ec2_instance_id" {
  description = "ID of the provisioned EC2 instance"
  value       = aws_instance.microservices_host.id
}

output "ec2_public_ip" {
  description = "Public IP address of the microservices EC2 host"
  value       = aws_instance.microservices_host.public_ip
}

output "ec2_public_dns" {
  description = "Public DNS name of the microservices EC2 host"
  value       = aws_instance.microservices_host.public_dns
}

output "ssh_command" {
  description = "SSH command to connect to the EC2 host"
  value       = "ssh ubuntu@${aws_instance.microservices_host.public_ip}"
}

output "nginx_gateway_url" {
  description = "Public URL for the Nginx reverse proxy"
  value       = "http://${aws_instance.microservices_host.public_ip}:8080"
}

output "grafana_url" {
  description = "Restricted URL for Grafana dashboard"
  value       = "http://${aws_instance.microservices_host.public_ip}:3000"
}

output "prometheus_url" {
  description = "Restricted URL for Prometheus UI"
  value       = "http://${aws_instance.microservices_host.public_ip}:9090"
}

output "ecr_repository_urls" {
  description = "Map of service names to Amazon ECR repository URLs"
  value       = { for k, repo in aws_ecr_repository.microservices : k => repo.repository_url }
}

output "ec2_iam_role_arn" {
  description = "IAM Role ARN attached to the EC2 host for ECR pulls"
  value       = aws_iam_role.ec2_ecr_role.arn
}
