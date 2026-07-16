# S3 Bucket mit einer kleinen config.json.
# Die EC2-Instanzen laden die Datei beim Start und geben sie
# als Environment Variable an den Container weiter.

resource "aws_s3_bucket" "config" {
  # bucket_prefix statt festem Namen: S3-Namen muessen global eindeutig sein
  bucket_prefix = "${var.project_name}-config-"

  # force_destroy erlaubt "terraform destroy", auch wenn Objekte im Bucket liegen
  force_destroy = true

  tags = {
    Name = "${var.project_name}-config"
  }
}

# Bucket bleibt privat - Zugriff nur ueber die IAM Role der EC2-Instanzen
resource "aws_s3_bucket_public_access_block" "config" {
  bucket = aws_s3_bucket.config.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_object" "config" {
  bucket       = aws_s3_bucket.config.id
  key          = "config.json"
  content_type = "application/json"

  content = jsonencode({
    message     = var.config_message
    environment = "demo"
    loaded_from = "s3"
  })
}
