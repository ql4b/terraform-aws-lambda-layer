# Basic example: publishes the files in ./layer as a Lambda layer for the
# provided.al2023 runtime on arm64. The layer content is mounted at /opt, so
# ./layer/bin/hello is available to functions as /opt/bin/hello.

terraform {
  required_version = ">= 1.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}

module "layer" {
  source = "../../"

  namespace = "myorg"
  name      = "hello"

  source_dir = "${path.module}/layer"
}

output "layer_arn" {
  value = module.layer.layer_arn
}
