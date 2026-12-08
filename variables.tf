variable "aws_region" {
  description = "AWS region for this application deployment"
  type        = string
  default     = "ap-south-1"
}

variable "instance_type" {
  description = "Application instance type"
  type        = string
  default     = "t3.micro"
}

variable "service_port" {
  description = "HTTP port served by the application process"
  type        = number
  default     = 8080
}
