resource "random_id" "suffix" {
  byte_length = 4
}

# Bucket pour l'état Terraform (backend)
resource "aws_s3_bucket" "tf_state" {
  bucket = "${var.bucket_prefix}-tfstate-${random_id.suffix.hex}"
  acl    = "private"

  versioning {
    enabled = true
  }

  force_destroy = true
}

# Bucket pour stocker les zips (layer + function) uploadés par la CI
resource "aws_s3_bucket" "layer_bucket" {
  bucket = "${var.bucket_prefix}-layers-${random_id.suffix.hex}"
  acl    = "private"

  force_destroy = true
}

# Table DynamoDB pour lock Terraform
resource "aws_dynamodb_table" "tf_locks" {
  name         = "${var.bucket_prefix}-tf-locks-${random_id.suffix.hex}"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "LockID"

  attribute {
    name = "LockID"
    type = "S"
  }

  tags = {
    ManagedBy = "terraform"
  }
}

output "tf_state_bucket" {
  value = aws_s3_bucket.tf_state.bucket
}

output "tf_state_dynamodb_table" {
  value = aws_dynamodb_table.tf_locks.name
}

output "layer_bucket" {
  value = aws_s3_bucket.layer_bucket.bucket
}