locals {
  use_prebuilt_zip = var.filename != null
  use_source_url   = var.source_url != null
  use_source_dir   = !local.use_prebuilt_zip && !local.use_source_url

  download_path = "${path.module}/build/${module.this.id}.zip"

  layer_filename = (
    local.use_prebuilt_zip ? var.filename :
    local.use_source_url ? local.download_path :
    data.archive_file.layer_zip[0].output_path
  )

  layer_source_code_hash = (
    local.use_source_dir ? data.archive_file.layer_zip[0].output_base64sha256 : null
  )
}

# Download zip from URL
resource "terraform_data" "download" {
  count = local.use_source_url ? 1 : 0

  input = var.source_url

  provisioner "local-exec" {
    command = "mkdir -p $(dirname ${local.download_path}) && curl -sSfL -o ${local.download_path} ${var.source_url}"
  }

  triggers_replace = [var.source_url]
}

# Create zip package from source directory
data "archive_file" "layer_zip" {
  count = local.use_source_dir ? 1 : 0

  type        = "zip"
  source_dir  = var.source_dir
  output_path = "${path.module}/build/${module.this.id}.zip"
}

# Lambda layer
resource "aws_lambda_layer_version" "this" {
  layer_name = module.this.id

  filename         = local.layer_filename
  source_code_hash = local.layer_source_code_hash

  compatible_runtimes      = var.compatible_runtimes
  compatible_architectures = var.compatible_architectures
  description              = var.description
  license_info             = var.license_info

  depends_on = [data.archive_file.layer_zip, terraform_data.download]

  lifecycle {
    precondition {
      condition     = module.this.id != ""
      error_message = "A 'name' or 'context' with a name must be provided."
    }
  }
}

# SSM parameters for layer integration
resource "aws_ssm_parameter" "layer_arn" {
  #checkov:skip=CKV2_AWS_34:Value is a non-secret resource identifier, so SecureString is not needed.
  count = var.enable_ssm_parameters ? 1 : 0

  name  = "/${module.this.id}/layer_arn"
  type  = "String"
  value = aws_lambda_layer_version.this.arn

  tags = module.this.tags
}

resource "aws_ssm_parameter" "layer_version" {
  #checkov:skip=CKV2_AWS_34:Value is a non-secret resource identifier, so SecureString is not needed.
  count = var.enable_ssm_parameters ? 1 : 0

  name  = "/${module.this.id}/layer_version"
  type  = "String"
  value = aws_lambda_layer_version.this.version

  tags = module.this.tags
}
