variable "region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

variable "lambda_function_name" {
  description = "Nom de la lambda function"
  type        = string
  default     = "flask-api"
}

variable "layer_name" {
  description = "Nom de la Lambda Layer"
  type        = string
  default     = "common-deps"
}

variable "function_timeout" {
  description = "Timeout lambda"
  type        = number
  default     = 30
}

variable "function_memory" {
  description = "Mémoire lambda (MB)"
  type        = number
  default     = 512
}

variable "function_url_auth_type" {
  description = "Auth type for Lambda Function URL (NONE or AWS_IAM)"
  type        = string
  default     = "AWS_IAM"
}

# Buckets où les artefacts seront stockés (générés par bootstrap)
variable "layer_s3_bucket" {
  description = "Bucket S3 où le zip de la layer sera uploadé"
  type        = string
}

variable "function_s3_bucket" {
  description = "Bucket S3 où le zip de la fonction sera uploadé"
  type        = string
}

variable "make_layer_public" {
  description = "Rendre la layer publique"
  type        = bool
  default     = false
}

variable "allowed_accounts" {
  description = "Liste d'IDs comptes AWS autorisés si make_layer_public=false"
  type        = list(string)
  default     = []
}