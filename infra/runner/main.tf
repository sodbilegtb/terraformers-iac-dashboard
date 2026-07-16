# GitLab Runner auf EC2 - selbst Infrastructure as Code.
# Laeuft im Default-VPC des Accounts (bewusst getrennt von der Projekt-VPC,
# damit der Runner die Plattform unabhaengig erstellen/zerstoeren kann).
#
# Der Runner bekommt eine IAM Role -> KEINE AWS Access Keys in GitLab noetig!
#
# Nach der Praesentation: terraform destroy nicht vergessen.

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

  default_tags {
    tags = {
      Project   = "terraformers-runner"
      ManagedBy = "terraform"
    }
  }
}

# --- Default-VPC verwenden (einfach, kein eigenes Netz noetig) ---
data "aws_vpc" "default" {
  default = true
}

data "aws_subnets" "default" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }
}

# --- Security Group: KEIN eingehender Traffic. Der Runner pollt GitLab
#     nur ausgehend per HTTPS. ---
resource "aws_security_group" "runner" {
  name        = "terraformers-runner-sg"
  description = "GitLab Runner - nur ausgehender Traffic"
  vpc_id      = data.aws_vpc.default.id

  egress {
    description = "Alles ausgehend (GitLab, AWS APIs, Paketquellen)"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# --- IAM Role fuer den Runner ---
# AdministratorAccess, weil Terraform auf dem Runner VPC, EC2, ALB, IAM,
# S3, ECR und CloudWatch erstellen/loeschen muss.
# Fuer eine Demo ok - in Produktion wuerde man die Rechte eng zuschneiden.
data "aws_iam_policy_document" "assume" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "runner" {
  name               = "terraformers-runner-role"
  assume_role_policy = data.aws_iam_policy_document.assume.json
}

resource "aws_iam_role_policy_attachment" "admin" {
  role       = aws_iam_role.runner.name
  policy_arn = "arn:aws:iam::aws:policy/AdministratorAccess"
}

resource "aws_iam_instance_profile" "runner" {
  name = "terraformers-runner-profile"
  role = aws_iam_role.runner.name
}

# --- EC2-Instanz ---
data "aws_ssm_parameter" "al2023" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}

resource "aws_instance" "runner" {
  ami                    = data.aws_ssm_parameter.al2023.value
  instance_type          = var.instance_type
  subnet_id              = data.aws_subnets.default.ids[0]
  vpc_security_group_ids = [aws_security_group.runner.id]
  iam_instance_profile   = aws_iam_instance_profile.runner.name

  metadata_options {
    http_tokens = "required"
    # Hop Limit 2, damit auch Prozesse in Docker-Containern
    # die Instance-Role nutzen koennten
    http_put_response_hop_limit = 2
  }

  root_block_device {
    volume_size = 20
    volume_type = "gp3"
  }

  user_data = templatefile("${path.module}/user_data_runner.sh.tpl", {
    gitlab_url   = var.gitlab_url
    runner_token = var.runner_token
  })

  user_data_replace_on_change = true

  tags = {
    Name = "terraformers-gitlab-runner"
  }
}
