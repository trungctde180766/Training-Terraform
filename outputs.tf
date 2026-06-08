output "web_public_ip" {
  description = "Public IP address of the EC2 web server"
  value       = aws_instance.web.public_ip
}

output "rds_endpoint" {
  description = "Endpoint of the RDS MySQL database"
  value       = aws_db_instance.mysql.endpoint
}

output "s3_bucket_name" {
  description = "Name of the S3 bucket created for static assets"
  value       = aws_s3_bucket.static_assets.bucket
}

output "vpc_id" {
  description = "The ID of the VPC"
  value       = module.vpc.vpc_id
}
