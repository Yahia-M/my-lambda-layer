# Création de la layer à partir d'un objet S3 (upload CI)
resource "aws_lambda_layer_version" "common_deps" {
  layer_name          = var.layer_name
  compatible_runtimes = var.compatible_runtimes
  description         = var.description
  license_info        = var.license_info

  # utilisation du zip uploadé sur S3 par la CI
  s3_bucket = var.layer_s3_bucket
  s3_key    = var.layer_s3_key

  # optionnel : si tu utilises la version d'objet
  # s3_object_version = var.layer_s3_object_version
}

resource "aws_lambda_layer_version_permission" "public" {
  count          = var.make_public ? 1 : 0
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