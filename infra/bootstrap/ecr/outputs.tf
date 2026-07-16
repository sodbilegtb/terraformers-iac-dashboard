output "ecr_repository_url" {
  description = "URL des ECR Repositories (fuer docker tag/push und image_uri der Plattform)"
  value       = aws_ecr_repository.dashboard.repository_url
}

output "ecr_repository_name" {
  description = "Name des ECR Repositories"
  value       = aws_ecr_repository.dashboard.name
}

output "ecr_repository_arn" {
  description = "ARN des ECR Repositories"
  value       = aws_ecr_repository.dashboard.arn
}
