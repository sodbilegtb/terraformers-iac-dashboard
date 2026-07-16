# Bootstrap-Schritt: Nur das ECR Repository.
# Muss VOR dem Docker-Build existieren, damit die Pipeline das Image pushen kann.

terraform {
  required_version = ">= 1.5"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

resource "aws_ecr_repository" "dashboard" {
  name                 = var.repository_name
  image_tag_mutability = "MUTABLE"

  # force_delete erlaubt "terraform destroy", auch wenn noch Images im Repo liegen
  force_delete = true

  image_scanning_configuration {
    scan_on_push = true
  }

  tags = {
    Project   = "terraformers-dashboard"
    ManagedBy = "terraform"
  }
}

# Lifecycle Policy: alte Images automatisch aufraeumen (Kostenkontrolle)
resource "aws_ecr_lifecycle_policy" "dashboard" {
  repository = aws_ecr_repository.dashboard.name

  policy = jsonencode({
    rules = [
      {
        rulePriority = 1
        description  = "Nur die letzten 5 Images behalten"
        selection = {
          tagStatus   = "any"
          countType   = "imageCountMoreThan"
          countNumber = 5
        }
        action = {
          type = "expire"
        }
      }
    ]
  })
}
