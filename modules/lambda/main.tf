############
# BUILD (local provisioners executed on the runner)
# The module builds layer.zip and function.zip from the repository root
############

# Build layer.zip from layer/requirements.txt into python/lib/python3.11/site-packages
resource "null_resource" "build_layer" {
  provisioner "local-exec" {
    interpreter = ["/bin/bash", "-lc"]
    command = <<EOT
set -e
ROOT_DIR="${path.module}/../.."
cd "${ROOT_DIR}"
rm -rf python || true
mkdir -p python/lib/python3.11/site-packages
if [ ! -f "${ROOT_DIR}/layer/requirements.txt" ]; then
  echo "Error: ${ROOT_DIR}/layer/requirements.txt not found"
  exit 1
fi
python3 -m pip install --upgrade pip
pip3 install -r "${ROOT_DIR}/layer/requirements.txt" -t python/lib/python3.11/site-packages
rm -f layer.zip
zip -r layer.zip python
ls -lh layer.zip
EOT
  }
}

# Build function.zip containing only application code (app/)
resource "null_resource" "build_function" {
  depends_on = [null_resource.build_layer]
  provisioner "local-exec" {
    interpreter = ["/bin/bash", "-lc"]
    command = <<EOT
set -e
ROOT_DIR="${path.module}/../.."
cd "${ROOT_DIR}"
rm -f function.zip
zip -r function.zip app -x "*/__pycache__/*"
ls -lh function.zip
EOT
  }
}

############
# UPLOAD: create aws_s3_bucket_object to upload the local zips into the provided S3 buckets
############

resource "aws_s3_bucket_object" "layer_zip" {
  depends_on = [null_resource.build_layer]
  bucket = var.layer_s3_bucket
  key    = "${var.lambda_function_name}/layer-${substr(filebase64sha256("${path.module}/../../layer.zip"),0,10)}.zip"
  source = "${path.module}/../../layer.zip"
  etag   = filemd5("${path.module}/../../layer.zip")
  content_type = "application/zip"
}

resource "aws_s3_bucket_object" "function_zip" {
  depends_on = [null_resource.build_function]
  bucket = var.function_s3_bucket
  key    = "${var.lambda_function_name}/function-${substr(filebase64sha256("${path.module}/../../function.zip"),0,10)}.zip"
  source = "${path.module}/../../function.zip"
  etag   = filemd5("${path.module}/../../function.zip")
  content_type = "application/zip"
}

############
# LAYER
############
resource "aws_lambda_layer_version" "common_deps" {
  layer_name          = var.layer_name
  compatible_runtimes = ["python3.11"]
  description         = "Layer built by Terraform module"
  s3_bucket           = var.layer_s3_bucket
  s3_key              = aws_s3_bucket_object.layer_zip.key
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

############
# IAM role and Lambda function
############
data "aws_iam_policy_document" "lambda_assume" {
  statement {
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["lambda.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "lambda_exec" {
  name               = "${var.lambda_function_name}-exec-role"
  assume_role_policy = data.aws_iam_policy_document.lambda_assume.json
}

resource "aws_iam_role_policy_attachment" "aws_lambda_basic" {
  role       = aws_iam_role.lambda_exec.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

resource "aws_lambda_function" "flask" {
  function_name = var.lambda_function_name
  s3_bucket     = var.function_s3_bucket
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