# IAM Role fuer EC2 mit minimalen Rechten:
# - ECR: Image pullen
# - S3: nur die config.json lesen
# - CloudWatch Logs: optional fuer Container-Logs

locals {
  # image_uri zerlegen, z.B.
  # 123456789012.dkr.ecr.eu-central-1.amazonaws.com/terraformers-dashboard:abc1234
  ecr_registry  = split("/", var.image_uri)[0]
  repo_and_tag  = split("/", var.image_uri)[1]
  ecr_repo_name = split(":", local.repo_and_tag)[0]
  image_tag     = length(split(":", local.repo_and_tag)) > 1 ? split(":", local.repo_and_tag)[1] : "latest"

  ecr_repo_arn = "arn:aws:ecr:${var.aws_region}:${data.aws_caller_identity.current.account_id}:repository/${local.ecr_repo_name}"
}

data "aws_iam_policy_document" "ec2_assume" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "ec2" {
  name               = "${var.project_name}-ec2-role"
  assume_role_policy = data.aws_iam_policy_document.ec2_assume.json
}

data "aws_iam_policy_document" "ec2_permissions" {
  # ECR Login-Token gilt immer fuer die ganze Registry -> Resource "*"
  statement {
    sid       = "EcrAuth"
    actions   = ["ecr:GetAuthorizationToken"]
    resources = ["*"]
  }

  # Image-Pull nur aus unserem Repository
  statement {
    sid = "EcrPull"
    actions = [
      "ecr:BatchCheckLayerAvailability",
      "ecr:GetDownloadUrlForLayer",
      "ecr:BatchGetImage",
    ]
    resources = [local.ecr_repo_arn]
  }

  # Nur Lesezugriff auf die config.json in unserem Bucket
  statement {
    sid       = "S3ConfigRead"
    actions   = ["s3:GetObject"]
    resources = ["${aws_s3_bucket.config.arn}/config.json"]
  }
}

resource "aws_iam_role_policy" "ec2" {
  name   = "${var.project_name}-ec2-policy"
  role   = aws_iam_role.ec2.id
  policy = data.aws_iam_policy_document.ec2_permissions.json
}

resource "aws_iam_instance_profile" "ec2" {
  name = "${var.project_name}-ec2-profile"
  role = aws_iam_role.ec2.name
}
