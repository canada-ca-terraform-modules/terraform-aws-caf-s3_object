terraform {
  required_version = ">= 1.9"
}

variable "s3_objects" {
  description = "S3 objects to deploy, keyed by name"
  type        = any
  default     = {}
}

module "s3_object" {
  source   = "github.com/canada-ca-terraform-modules/terraform-aws-caf-s3_object.git?ref=v1.0.0"
  for_each = var.s3_objects

  userDefinedString = each.key
  env               = var.env
  s3_object         = each.value
  tags              = var.tags
}
