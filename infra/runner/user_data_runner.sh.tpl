#!/bin/bash
# Bootstrapping des GitLab Runners:
# Docker, Git, Terraform, gitlab-runner installieren und bei GitLab registrieren.
# Log: /var/log/user-data.log

set -euxo pipefail
exec > /var/log/user-data.log 2>&1

# --- Basis-Tools ---
dnf install -y docker git dnf-plugins-core
systemctl enable --now docker

# --- Terraform (offizielles HashiCorp-Repo) ---
dnf config-manager --add-repo https://rpm.releases.hashicorp.com/AmazonLinux/hashicorp.repo
dnf install -y terraform
terraform -version

# --- GitLab Runner ---
curl -L "https://packages.gitlab.com/install/repositories/runner/gitlab-runner/script.rpm.sh" | bash
dnf install -y gitlab-runner

# gitlab-runner-User darf Docker benutzen
usermod -aG docker gitlab-runner

# --- Registrieren (neuer Token-Flow: Tags werden im GitLab-UI gesetzt) ---
gitlab-runner register --non-interactive \
  --url "${gitlab_url}" \
  --token "${runner_token}" \
  --executor shell \
  --description "terraformers-aws-ec2-runner"

systemctl enable --now gitlab-runner
gitlab-runner verify
