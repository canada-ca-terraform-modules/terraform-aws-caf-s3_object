## One object per module instance. At most one of content, content_base64 or source carries the body; with none the object
## is empty, which is how a key ending in "/" makes an empty folder. The content is shown in plans unless the caller marks it
## sensitive (sensitive(...) on the value it passes), and it is kept in the state either way.
locals {
  # Only whether a body is set is revealed, never the body, so the preconditions can name the keys although the content is sensitive.
  body-keys = [for k in ["content", "content_base64", "source"] : k if nonsensitive(try(var.s3_object[k], null) != null)]
}

resource "aws_s3_object" "this" {
  bucket                        = try(var.s3_object.bucket, null)
  key                           = local.object-key
  content                       = try(var.s3_object.content, null)
  content_base64                = try(var.s3_object.content_base64, null)
  source                        = try(var.s3_object.source, null)
  source_hash                   = try(var.s3_object.source_hash, null)
  etag                          = try(var.s3_object.etag, null)
  acl                           = try(var.s3_object.acl, null)
  bucket_key_enabled            = try(var.s3_object.bucket_key_enabled, null)
  cache_control                 = try(var.s3_object.cache_control, null)
  checksum_algorithm            = try(var.s3_object.checksum_algorithm, null)
  content_disposition           = try(var.s3_object.content_disposition, null)
  content_encoding              = try(var.s3_object.content_encoding, null)
  content_language              = try(var.s3_object.content_language, null)
  content_type                  = try(var.s3_object.content_type, null)
  force_destroy                 = try(var.s3_object.force_destroy, null)
  kms_key_id                    = try(var.s3_object.kms_key_id, null)
  metadata                      = try(var.s3_object.metadata, null)
  object_lock_legal_hold_status = try(var.s3_object.object_lock_legal_hold_status, null)
  object_lock_mode              = try(var.s3_object.object_lock_mode, null)
  object_lock_retain_until_date = try(var.s3_object.object_lock_retain_until_date, null)
  region                        = try(var.s3_object.region, null)
  server_side_encryption        = try(var.s3_object.server_side_encryption, null)
  storage_class                 = try(var.s3_object.storage_class, null)
  website_redirect              = try(var.s3_object.website_redirect, null)

  # Tags - Merging tags provided by ESLZ with tags provided by the user.
  tags = merge(var.tags, try(var.s3_object.tags, {}), local.module_tag)

  lifecycle {
    precondition {
      condition     = try(var.s3_object.bucket, null) != null && try(var.s3_object.bucket, "") != ""
      error_message = "Set s3_object.bucket: the name of the bucket that holds the object."
    }
    precondition {
      condition     = local.object-key != ""
      error_message = "The object key is empty: s3_object.key is an empty string; leave it out to use \"<env>/<userDefinedString>\"."
    }
    precondition {
      condition     = !startswith(local.object-key, "/")
      error_message = "Object key \"${local.object-key}\" begins with \"/\": the first path level would have no name. Write the key without the leading slash."
    }
    precondition {
      condition     = local.key-bytes <= 1024
      error_message = "The object key is ${local.key-bytes} bytes; an S3 key has at most 1024 bytes of UTF-8."
    }
    precondition {
      condition     = length(local.body-keys) <= 1
      error_message = "Set at most one of s3_object.content, s3_object.content_base64 or s3_object.source (set: ${join(", ", local.body-keys)})."
    }
  }
}
