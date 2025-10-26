# IAM role for Lambda
resource "aws_iam_role" "lambda_exec" {
  name = "${var.lambda_function_name}-exec-role"

  assume_role_policy = data.aws_iam_policy_document.lambda_assume_role.json
}

data "aws_iam_policy_document" "lambda_assume_role" {
  statement {
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["lambda.amazonaws.com"]
    }
  }
}

resource "aws_iam_role_policy_attachment" "aws_lambda_basic" {
  role       = aws_iam_role.lambda_exec.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

# Lambda function: use the S3 object uploaded by aws_s3_bucket_object.function_zip
resource "aws_lambda_function" "flask" {
  function_name = var.lambda_function_name
  s3_bucket     = var.layer_s3_bucket
  s3_key        = aws_s3_bucket_object.function_zip.key
  handler       = "app.lambda_function.lambda_handler"
  runtime       = "python3.11"
  role          = aws_iam_role.lambda_exec.arn
  timeout       = var.function_timeout
  memory_size   = var.function_memory

  layers = [
    aws_lambda_layer_version.common_deps.arn
  ]

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_lambda_function_url" "flask_url" {
  function_name      = aws_lambda_function.flask.function_name
  authorization_type = var.function_url_auth_type
}