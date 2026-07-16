variable "aws_region" {
  description = "AWS Region"
  type        = string
  default     = "eu-central-1"
}

variable "instance_type" {
  description = "Instance Type fuer den Runner (t3.small reicht fuer Terraform + Docker-Builds)"
  type        = string
  default     = "t3.small"
}

variable "gitlab_url" {
  description = "URL der GitLab-Instanz, z.B. https://gitlab.rz.htw-berlin.de"
  type        = string
}

variable "runner_token" {
  description = "Runner Authentication Token (glrt-...) aus GitLab: Settings > CI/CD > Runners > New project runner. NIEMALS committen - per -var oder TF_VAR_runner_token uebergeben!"
  type        = string
  sensitive   = true
}
