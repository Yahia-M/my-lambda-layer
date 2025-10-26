output "tf_state_bucket" {
  value = aws_s3_bucket.tf_state.bucket
}

output "tf_state_dynamodb_table" {
  value = aws_dynamodb_table.tf_locks.name
}

output "layer_bucket" {
  value = aws_s3_bucket.layer_bucket.bucket
}