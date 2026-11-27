s3_objects = {
  app-config = {                  # Key defines the userDefinedString; the object key is "<env>/app-config"
    bucket  = "g3ng-app-1a2b3c4d" # Required: the name of the bucket
    content = "setting=value"     # The body: set at most one of content, content_base64 or source (none: an empty object)
    # content_base64 = "c2V0dGluZz12YWx1ZQ==" # Instead of content: a body in base64
    # source         = "files/app.conf"       # Instead of content: a file to upload
    # source_hash    = filemd5("files/app.conf") # Optional with source: uploads again when the hash changes

    # --- Naming ---
    # key = "app/config/app.conf" # Optional: the whole key, overriding "<env>/<key>"; at most 1024 bytes, not beginning with "/".
    #                             # A key ending in "/" and no body is an empty folder

    # --- Headers and storage ---
    # content_type        = "text/plain"      # Optional
    # content_disposition = "attachment"      # Optional
    # content_encoding    = "gzip"            # Optional
    # content_language    = "en-CA"           # Optional
    # cache_control       = "no-store"        # Optional
    # website_redirect    = "/other"          # Optional
    # storage_class       = "STANDARD"        # Optional: STANDARD (default), STANDARD_IA, ONEZONE_IA, INTELLIGENT_TIERING, GLACIER, ...
    # metadata            = { owner = "team-x" } # Optional: user-defined metadata
    # etag                = filemd5("files/app.conf") # Optional: triggers an update when it changes

    # --- Encryption, checksum and ACL ---
    # server_side_encryption = "aws:kms"      # Optional: AES256 or aws:kms (default: the bucket's)
    # kms_key_id             = "alias/app"    # Optional: the KMS key of aws:kms
    # bucket_key_enabled     = true           # Optional: use an S3 Bucket Key with aws:kms
    # checksum_algorithm     = "SHA256"       # Optional: CRC32, CRC32C, CRC64NVME, SHA1 or SHA256
    # acl                    = "private"      # Optional: a canned ACL (the bucket must allow ACLs)

    # --- Object Lock ---
    # object_lock_mode              = "GOVERNANCE"           # Optional: GOVERNANCE or COMPLIANCE
    # object_lock_retain_until_date = "2027-01-01T00:00:00Z" # Optional: with object_lock_mode
    # object_lock_legal_hold_status = "ON"                   # Optional: ON or OFF

    # --- The rest ---
    # force_destroy = true             # Optional: delete every version of the object at the destroy (a versioned bucket)
    # region        = "ca-central-1"   # Optional: Default: the provider's region
    # tags = {                         # Optional: merged with ESLZ-level tags
    #   owner = "team-x"
    # }
  }
}
