# Build zips locally (via provisioner local-exec) then upload them to S3 via aws_s3_bucket_object.
# This makes Terraform build the artifacts and upload them, so "tout" est fait par Terraform.
#
# Prérequis sur le runner : bash, zip, python3, pip

# Build layer.zip from layer/requirements.txt into python/lib/python3.11/site-packages
resource "null_resource" "build_layer" {
  provisioner "local-exec" {
    interpreter = ["/bin/bash", "-lc"]
    command = <<EOT
set -e
ROOT_DIR="${path.module}/.."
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
ROOT_DIR="${path.module}/.."
cd "${ROOT_DIR}"
rm -f function.zip
zip -r function.zip app -x "*/__pycache__/*"
ls -lh function.zip
EOT
  }
}

# Upload layer.zip to the S3 bucket created by the bootstrap (pass bucket name into var.layer_s3_bucket)
resource "aws_s3_bucket_object" "layer_zip" {
  depends_on = [null_resource.build_layer]
  bucket = var.layer_s3_bucket
  key    = "${var.lambda_function_name}/layer-${substr(filebase64sha256("${path.module}/../layer.zip"),0,10)}.zip"
  source = "${path.module}/../layer.zip"
  etag   = filemd5("${path.module}/../layer.zip")
  content_type = "application/zip"
}

# Upload function.zip to S3
resource "aws_s3_bucket_object" "function_zip" {
  depends_on = [null_resource.build_function]
  bucket = var.layer_s3_bucket
  key    = "${var.lambda_function_name}/function-${substr(filebase64sha256("${path.module}/../function.zip"),0,10)}.zip"
  source = "${path.module}/../function.zip"
  etag   = filemd5("${path.module}/../function.zip")
  content_type = "application/zip"
}