variable "aws_region" {
  description = "AWS Region fuer das Projekt"
  type        = string
  default     = "eu-central-1"
}

variable "repository_name" {
  description = "Name des ECR Repositories"
  type        = string
  default     = "terraformers-dashboard"
}
