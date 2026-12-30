# Unit tests for terraform-aws-lambda-layer.
# These run with `command = plan` against mocked providers: no real resources
# are created and no AWS credentials are needed.

mock_provider "aws" {}
mock_provider "archive" {}

variables {
  namespace  = "test"
  name       = "layer"
  source_dir = "examples/basic/layer"
}

run "defaults" {
  command = plan

  assert {
    condition     = aws_lambda_layer_version.this.layer_name == "test-layer"
    error_message = "Layer name should come from the label."
  }

  assert {
    condition     = contains(aws_lambda_layer_version.this.compatible_runtimes, "provided.al2023")
    error_message = "compatible_runtimes should default to provided.al2023."
  }

  assert {
    condition     = contains(aws_lambda_layer_version.this.compatible_architectures, "arm64") && length(aws_lambda_layer_version.this.compatible_architectures) == 1
    error_message = "compatible_architectures should default to arm64 only."
  }

  assert {
    condition     = length(data.archive_file.layer_zip) == 1
    error_message = "A zip should be built from source_dir by default."
  }

  assert {
    condition     = length(terraform_data.download) == 0
    error_message = "Nothing should be downloaded by default."
  }
}

run "ssm_parameters_by_default" {
  command = plan

  assert {
    condition     = length(aws_ssm_parameter.layer_arn) == 1 && length(aws_ssm_parameter.layer_version) == 1
    error_message = "SSM parameters should be created by default."
  }

  assert {
    condition     = aws_ssm_parameter.layer_arn[0].name == "/test-layer/layer_arn"
    error_message = "SSM parameter names should be prefixed with /<layer name>/."
  }
}

run "ssm_parameters_disabled" {
  command = plan

  variables {
    enable_ssm_parameters = false
  }

  assert {
    condition     = length(aws_ssm_parameter.layer_arn) == 0 && length(aws_ssm_parameter.layer_version) == 0
    error_message = "No SSM parameters should be created when disabled."
  }
}

run "prebuilt_zip" {
  command = plan

  variables {
    source_dir = null
    filename   = "layer.zip"
  }

  assert {
    condition     = length(data.archive_file.layer_zip) == 0
    error_message = "No archive should be built when filename is set."
  }

  assert {
    condition     = aws_lambda_layer_version.this.filename == "layer.zip"
    error_message = "The prebuilt zip should be used as the layer package."
  }
}

run "source_url" {
  command = plan

  variables {
    source_dir = null
    source_url = "https://example.com/layer.zip"
  }

  assert {
    condition     = length(terraform_data.download) == 1
    error_message = "A download should be planned when source_url is set."
  }

  assert {
    condition     = length(data.archive_file.layer_zip) == 0
    error_message = "No archive should be built when source_url is set."
  }
}

run "rejects_bad_architecture" {
  command = plan

  variables {
    compatible_architectures = ["mips"]
  }

  expect_failures = [var.compatible_architectures]
}
