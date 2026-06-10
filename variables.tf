variable "source_dir" {
  type        = string
  description = "Path to the source directory containing layer code"
  default     = null
}

variable "filename" {
  type        = string
  description = "Path to pre-built zip file (alternative to source_dir)"
  default     = null
}

variable "compatible_runtimes" {
  type        = list(string)
  description = "List of runtimes this layer is compatible with"
  default     = ["provided.al2023"]
}

variable "compatible_architectures" {
  type        = list(string)
  description = "List of architectures this layer is compatible with"
  default     = ["arm64"]

  validation {
    condition = alltrue([
      for arch in var.compatible_architectures : contains(["x86_64", "arm64"], arch)
    ])
    error_message = "Architectures must be either x86_64 or arm64."
  }
}

variable "description" {
  type        = string
  description = "Description of the layer"
  default     = null
}

variable "license_info" {
  type        = string
  description = "License info for the layer"
  default     = null
}

variable "enable_ssm_parameters" {
  type        = bool
  description = "Whether to create SSM parameters for layer ARN and version"
  default     = true
}

variable "source_url" {
  type        = string
  description = "URL to download a pre-built layer zip (e.g. GitHub Release asset)"
  default     = null
}
