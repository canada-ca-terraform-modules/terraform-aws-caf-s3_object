## aws_s3_object `key`: at most 1024 bytes of UTF-8, and a key that begins with "/" makes an empty first path level the
## console shows as a folder with no name. The key is the name of the object and a path, so it is never altered: the caller
## spells it, and it keeps its case. The auto-derived key is "<env>/<userDefinedString>", like the path of an SSM parameter; s3_object.key overrides it with a full
## path (a key ending in "/" is the usual way to make an empty folder). A key that breaks a rule is rejected by a
## precondition, not changed, because changing it would write the object somewhere the caller did not name.
locals {
  key-auto   = "${var.env}/${var.userDefinedString}"
  key-custom = try(var.s3_object.key, null)
  object-key = local.key-custom != null ? local.key-custom : local.key-auto

  # Bytes of the UTF-8 key: the base64 text is four characters for each three bytes, less the "=" padding.
  key-base64  = textencodebase64(local.object-key, "UTF-8")
  key-padding = length(local.key-base64) - length(trimsuffix(trimsuffix(local.key-base64, "="), "="))
  key-bytes   = length(local.key-base64) / 4 * 3 - local.key-padding
}
