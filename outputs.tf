# Layer outputs
output "layer_arn" {
  description = "Lambda layer ARN"
  value       = aws_lambda_layer_version.this.arn
}

output "layer_version" {
  description = "Lambda layer version"
  value       = aws_lambda_layer_version.this.version
}

output "layer_created_date" {
  description = "Lambda layer creation date"
  value       = aws_lambda_layer_version.this.created_date
}

output "layer_source_code_hash" {
  description = "Lambda layer source code hash"
  value       = aws_lambda_layer_version.this.source_code_hash
}

output "layer_source_code_size" {
  description = "Lambda layer source code size"
  value       = aws_lambda_layer_version.this.source_code_size
}

# Package outputs
output "package_path" {
  description = "Path to the layer deployment package"
  value       = local.use_prebuilt_zip ? var.filename : data.archive_file.layer_zip[0].output_path
}

output "package_size" {
  description = "Size of the layer deployment package"
  value       = local.use_prebuilt_zip ? null : data.archive_file.layer_zip[0].output_size
}

# SSM parameter outputs
output "ssm_parameters" {
  description = "SSM parameter names for layer integration"
  value = var.enable_ssm_parameters ? {
    layer_arn     = aws_ssm_parameter.layer_arn[0].name
    layer_version = aws_ssm_parameter.layer_version[0].name
  } : null
}