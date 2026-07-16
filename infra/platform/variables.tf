variable "aws_region" {
  description = "AWS Region fuer das Projekt"
  type        = string
  default     = "eu-central-1"
}

variable "project_name" {
  description = "Projektname, wird als Prefix fuer Ressourcennamen verwendet"
  type        = string
  default     = "terraformers"
}

variable "vpc_cidr" {
  description = "CIDR-Block der VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "instance_type" {
  description = "EC2 Instance Type (klein halten wegen Kosten)"
  type        = string
  default     = "t3.micro"
}

variable "instance_count" {
  description = "Anzahl der EC2-Instanzen hinter dem ALB"
  type        = number
  default     = 2
}

variable "image_uri" {
  description = "Vollstaendige ECR Image URI inkl. Tag, z.B. 123456789012.dkr.ecr.eu-central-1.amazonaws.com/terraformers-dashboard:abc1234"
  type        = string
}

variable "config_message" {
  description = "Nachricht, die als config.json in S3 abgelegt und im Dashboard angezeigt wird"
  type        = string
  default     = "Hallo aus dem S3 Config Bucket - geladen beim EC2-Start!"
}
