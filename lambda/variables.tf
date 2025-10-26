variable "region" {
  type    = string
  default = "us-east-1"
}

variable "lambda_function_name" {
  type    = string
  default = "flask-api"
}

variable "layer_name" {
  type    = string
  default = "common-deps"
}

variable "function_timeout" {
  type    = number
  default = 30
}

variable "function_memory" {
  type    = number
  default = 512
}

variable "function_url_auth_type" {
  type    = string
  default = "AWS_IAM"
}

variable "layer_s3_bucket" {
  type = string
  default = ""
}

variable "function_s3_bucket" {
  type = string
  default = ""
}

variable "make_layer_public" {
  type = bool
  default = false
}

variable "allowed_accounts" {
  type = list(string)
  default = []
}