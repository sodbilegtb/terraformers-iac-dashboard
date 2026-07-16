# Zwei EC2-Instanzen (eine pro AZ), die per User Data
# Docker installieren, das Image aus ECR pullen und den Container starten.

# Aktuelles Amazon Linux 2023 AMI ueber den offiziellen SSM Parameter
data "aws_ssm_parameter" "al2023" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}

resource "aws_instance" "app" {
  count = var.instance_count

  ami                    = data.aws_ssm_parameter.al2023.value
  instance_type          = var.instance_type
  subnet_id              = aws_subnet.public[count.index % 2].id
  vpc_security_group_ids = [aws_security_group.ec2.id]
  iam_instance_profile   = aws_iam_instance_profile.ec2.name

  # IMDSv2 erzwingen (Best Practice)
  metadata_options {
    http_tokens   = "required"
    http_endpoint = "enabled"
  }

  user_data = templatefile("${path.module}/user_data.sh.tpl", {
    aws_region    = var.aws_region
    ecr_registry  = local.ecr_registry
    image_uri     = var.image_uri
    image_tag     = local.image_tag
    config_bucket = aws_s3_bucket.config.bucket
  })

  # user_data-Aenderungen sollen die Instanz neu erstellen
  user_data_replace_on_change = true

  # config.json muss existieren, bevor die Instanz startet
  depends_on = [aws_s3_object.config]

  tags = {
    Name = "${var.project_name}-web-${count.index + 1}"
  }
}
