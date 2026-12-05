data "aws_vpc" "default" {
  default = true
}

resource "aws_security_group" "microservices_host" {
  name        = "${var.project_name}-ec2-sg"
  description = "Security group for microservices EC2 host (restricted SSH and monitoring access)"
  vpc_id      = data.aws_vpc.default.id

  ingress {
    description = "SSH access restricted to approved CIDR"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.allowed_ssh_cidr]
  }

  ingress {
    description = "Nginx reverse proxy gateway port"
    from_port   = 8080
    to_port     = 8080
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "Grafana dashboard restricted to approved admin CIDR"
    from_port   = 3000
    to_port     = 3000
    protocol    = "tcp"
    cidr_blocks = [var.allowed_admin_cidr]
  }

  ingress {
    description = "Prometheus UI restricted to approved admin CIDR"
    from_port   = 9090
    to_port     = 9090
    protocol    = "tcp"
    cidr_blocks = [var.allowed_admin_cidr]
  }

  egress {
    description = "Allow all outbound traffic (ECR pull, APT, Docker Hub)"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.project_name}-ec2-sg"
  }
}
