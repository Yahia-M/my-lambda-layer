output "lambda_function_name" {
  value = aws_lambda_function.flask.function_name
}

output "lambda_function_arn" {
  value = aws_lambda_function.flask.arn
}

output "lambda_function_url" {
  value = aws_lambda_function_url.flask_url.function_url
}

output "layer_arn" {
  value = aws_lambda_layer_version.common_deps.arn
}