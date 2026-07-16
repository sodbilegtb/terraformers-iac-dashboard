output "alb_url" {
  description = "URL des Browser-Dashboards"
  value       = "http://${aws_lb.main.dns_name}"
}

output "cloudwatch_dashboard_name" {
  description = "Name des CloudWatch Dashboards"
  value       = aws_cloudwatch_dashboard.main.dashboard_name
}

output "s3_config_bucket_name" {
  description = "Name des S3 Config Buckets"
  value       = aws_s3_bucket.config.bucket
}

output "instance_ids" {
  description = "IDs der EC2-Instanzen"
  value       = aws_instance.app[*].id
}

output "image_uri" {
  description = "Deploytes Container Image"
  value       = var.image_uri
}
