///Bucket Creation for Admin Frontend
#-----------------------------------------------------------------------------------
resource "aws_s3_bucket" "frontend_admin_bucket" {
  bucket = var.frontend_admin_bucket_name
  tags = {
    "Name" = "frontend_admin_bucket"
  }
}
resource "aws_s3_bucket_acl" "frontend_admin_bucket" {
  bucket = aws_s3_bucket.frontend_admin_bucket.id
  acl    = "public-read"
}
resource "aws_s3_bucket_website_configuration" "frontend_admin_bucket" {
  bucket = aws_s3_bucket.frontend_admin_bucket.id
  index_document {
    suffix = "index.html"
  }
  error_document {
    key = "index.html"
  }
}
resource "aws_s3_bucket_policy" "frontend_admin_bucket" {
  bucket = aws_s3_bucket.frontend_admin_bucket.id
  policy = <<EOF
  {
	"Version": "2012-10-17",
	"Statement": [{
		"Sid": "PublicReadGetObject",
		"Effect": "Allow",
		"Principal": "*",
		"Action": [
			"s3:GetObject"
		],
		"Resource": [
			"arn:aws:s3:::${var.frontend_admin_bucket_name}/*"
		]
	}]
}
EOF
}

///Bucket Creation for DB Backup
#-----------------------------------------------------------------------------------
resource "aws_s3_bucket" "backup_bucket" {
  bucket = var.db_backup_bucket_name
}
resource "aws_s3_bucket_acl" "backup_bucket" {
  bucket = aws_s3_bucket.backup_bucket.id
  acl    = "private"
}
resource "aws_s3_bucket_public_access_block" "backup_bucket" {
  bucket                  = aws_s3_bucket.backup_bucket.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}
#-----------------------------------------------------------------------------------

///Bucket Creation for Media
#-----------------------------------------------------------------------------------
resource "aws_s3_bucket" "media_bucket" {
  bucket = var.media_bucket_name
}
resource "aws_s3_bucket_acl" "media_bucket" {
  bucket = aws_s3_bucket.media_bucket.id
  acl    = "private"
}
resource "aws_s3_bucket_public_access_block" "media_bucket" {
  bucket                  = aws_s3_bucket.media_bucket.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}
#-----------------------------------------------------------------------------------