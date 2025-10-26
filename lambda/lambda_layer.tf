# Use the S3 object uploaded by aws_s3_bucket_object to create the Lambda Layer
resource "aws_lambda_layer_version" "common_deps" {
  layer_name          = var.layer_name
  compatible_runtimes = var.compatible_runtimes
  description         = var.description
  license_info        = var.license_info

  s3_bucket = var.layer_s3_bucket
  s3_key    = aws_s3_bucket_object.layer_zip.key
}

resource "aws_lambda_layer_version_permission" "public" {
  count          = var.make_layer_public ? 1 : 0
  layer_name     = aws_lambda_layer_version.common_deps.layer_name
  version_number = aws_lambda_layer_version.common_deps.version
  statement_id   = "public-access"
  action         = "lambda:GetLayerVersion"
  principal      = "*"
}

resource "aws_lambda_layer_version_permission" "allow_account" {
  for_each       = toset(var.allowed_accounts)
  layer_name     = aws_lambda_layer_version.common_deps.layer_name
  version_number = aws_lambda_layer_version.common_deps.version
  statement_id   = "account-access-${each.key}"
  action         = "lambda:GetLayerVersion"
  principal      = each.key
}