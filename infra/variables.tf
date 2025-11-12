variable "project_name" {
  type        = string
  default     = "beyza-media-pipeline"
  description = "Project name prefix for resources"
}

variable "raw_bucket_name" {
  type        = string
  default     = null
  description = "Optional: custom name for raw bucket (must be globally unique). If null, a name will be generated."
}

variable "processed_bucket_name" {
  type        = string
  default     = null
  description = "Optional: custom name for processed bucket (must be globally unique). If null, a name will be generated."
}

variable "presigned_url_expiry_seconds" {
  type        = number
  default     = 900
  description = "Expiry for presigned PUT URL (in seconds)"
}