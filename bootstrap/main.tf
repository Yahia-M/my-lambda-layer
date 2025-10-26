# appel du module bootstrap local
module "bootstrap" {
  source        = "../modules/bootstrap"
  region        = var.region
  bucket_prefix = var.bucket_prefix
}

output "tf_state_bucket" {
  value = module.bootstrap.tf_state_bucket
}

output "tf_state_dynamodb_table" {
  value = module.bootstrap.tf_state_dynamodb_table
}

output "layer_bucket" {
  value = module.bootstrap.layer_bucket
}