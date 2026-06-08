resource "random_id" "bucket_id" {
  byte_length = 4
}

resource "aws_s3_bucket" "static_assets" {
  bucket = "${var.project_name}-static-assets-${random_id.bucket_id.hex}"

  tags = {
    Name = "${var.project_name}-static-assets"
  }
}

# Optional: Disable block public access if you want assets to be fully public
resource "aws_s3_bucket_public_access_block" "static_assets_access" {
  bucket = aws_s3_bucket.static_assets.id

  block_public_acls       = false
  block_public_policy     = false
  ignore_public_acls      = false
  restrict_public_buckets = false
}
