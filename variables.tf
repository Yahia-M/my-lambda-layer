variable "region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

variable "bucket_prefix" {
  description = "Préfixe utilisé pour nommer les buckets créés par le bootstrap (doit être unique)"
  type        = string
  default     = "my-lambda-layer"
}