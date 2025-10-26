output "layer_arn" {
  description = "ARN de la layer (sans numéro de version)"
  value       = aws_lambda_layer_version.common_deps.arn
}

output "layer_version" {
  description = "Numéro de version"
  value       = aws_lambda_layer_version.common_deps.version
}

output "layer_version_arn" {
  description = "ARN complet avec numéro de version"
  value       = aws_lambda_layer_version.common_deps.qualified_arn
}

output "is_public" {
  description = "Indique si la permission publique a été créée"
  value       = length(aws_lambda_layer_version_permission.public) > 0
}