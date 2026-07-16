terraform {
  required_version = ">= 1.5"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  # Lokal: State liegt als terraform.tfstate im Ordner (Standard).
  # In GitLab CI/CD erzeugt die Pipeline eine backend_override.tf mit
  # 'backend "http" {}' und nutzt den GitLab-managed Terraform State.
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project   = var.project_name
      Team      = "team-terraformers"
      ManagedBy = "terraform"
    }
  }
}

data "aws_caller_identity" "current" {}
