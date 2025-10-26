# appel du module lambda local
module "app" {
  source = "../modules/lambda"

  region               = var.region
  lambda_function_name = var.lambda_function_name
  layer_name           = var.layer_name
  function_timeout     = var.function_timeout
  function_memory      = var.function_memory
  function_url_auth_type = var.function_url_auth_type

  # bucket names fournis via la CI (bootstrap outputs)
  layer_s3_bucket     = var.layer_s3_bucket
  function_s3_bucket  = var.function_s3_bucket
  make_layer_public   = var.make_layer_public
  allowed_accounts    = var.allowed_accounts
}

output "lambda_function_name" {
  value = module.app.lambda_function_name
}

output "lambda_function_arn" {
  value = module.app.lambda_function_arn
}

output "lambda_function_url" {
  value = module.app.lambda_function_url
}

output "layer_arn" {
  value = module.app.layer_arn
}