
# LaQueコンテンツ保管用のS3バケット名
data "external" "laque_bucket_name" {
  program = ["/bin/bash", "./naming.sh", "laque"]
}

# LaQueコンテンツ保管用のS3バケット
resource "aws_s3_bucket" "laque_bucket" {
  bucket = data.external.laque_bucket_name.result.name

  tags = {
    Name = data.external.laque_bucket_name.result.name
  }
}

# LaQueコンテンツ保管用S3バケットのパブリックアクセスブロック設定
resource "aws_s3_bucket_public_access_block" "laque_bucket" {
  bucket                  = aws_s3_bucket.laque_bucket.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_ownership_controls" "laque_bucket" {
  bucket = aws_s3_bucket.laque_bucket.id

  rule {
    object_ownership = "BucketOwnerEnforced"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "laque_bucket" {
  bucket = aws_s3_bucket.laque_bucket.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
    bucket_key_enabled = true
  }
}
