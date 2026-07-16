#!/bin/bash
# User Data: laeuft einmal beim ersten Boot der EC2-Instanz.
# Installiert Docker, laedt die Config aus S3, pullt das Image aus ECR
# und startet den Container.
# Hinweis: Shell-Variablen hier OHNE geschweifte Klammern schreiben,
# weil $${...} sonst mit Terraform-Template-Syntax kollidiert.

set -euxo pipefail
exec > /var/log/user-data.log 2>&1

# --- Docker installieren ---
dnf install -y docker
systemctl enable --now docker

# --- Instance-Metadaten holen (IMDSv2) ---
TOKEN=$(curl -sX PUT "http://169.254.169.254/latest/api/token" \
  -H "X-aws-ec2-metadata-token-ttl-seconds: 21600")
INSTANCE_ID=$(curl -s -H "X-aws-ec2-metadata-token: $TOKEN" \
  http://169.254.169.254/latest/meta-data/instance-id)
AZ=$(curl -s -H "X-aws-ec2-metadata-token: $TOKEN" \
  http://169.254.169.254/latest/meta-data/placement/availability-zone)

# --- Config aus S3 laden ---
if aws s3 cp "s3://${config_bucket}/config.json" /opt/config.json --region ${aws_region}; then
  CONFIG_JSON=$(cat /opt/config.json)
else
  CONFIG_JSON='{"message":"config.json konnte nicht aus S3 geladen werden"}'
fi

# --- Bei ECR anmelden und Image pullen ---
aws ecr get-login-password --region ${aws_region} \
  | docker login --username AWS --password-stdin ${ecr_registry}

docker pull ${image_uri}

# --- Container starten: Host-Port 80 -> Container-Port 3000 ---
docker run -d \
  --name dashboard \
  --restart always \
  -p 80:3000 \
  -e INSTANCE_ID="$INSTANCE_ID" \
  -e AVAILABILITY_ZONE="$AZ" \
  -e IMAGE_TAG="${image_tag}" \
  -e CONFIG_JSON="$CONFIG_JSON" \
  ${image_uri}
