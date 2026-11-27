variable "tags" {
  description = "Tags applied to all resources (merged with s3_object.tags)"
  type        = map(string)
  default     = {}
}

variable "env" {
  description = "(Required) env value used in name generation"
  type        = string
}

variable "userDefinedString" {
  description = "(Required) UserDefinedString part of the key of the object"
  type        = string
}

variable "s3_object" {
  description = "(Required) Object describing the S3 object: its bucket and its content (see TFVars Parameters in the README). Optional `key` overrides the auto-derived key \"<env>/<userDefinedString>\"."
  type        = any
  default     = {}
}
