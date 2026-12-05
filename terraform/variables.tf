
variable "region" {
  type    = string
  default = "ap-south-2"
}

variable "my_ip" {
  type        = string
  description = "Your public IP in CIDR form, e.g. 1.2.3.4/32"
}

variable "public_key_path" {
  type    = string
  default = "~/.ssh/devops-key.pub"
}

variable "instance_type" {
  type    = string
  default = "t3.micro"
}

variable "service_names" {
  type    = list(string)
  default = ["user-service", "product-service", "order-service"]
}
