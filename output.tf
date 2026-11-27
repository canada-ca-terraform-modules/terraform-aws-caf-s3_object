output "id" {
  description = "Returns the ID of the object (its key)"
  value       = aws_s3_object.this.id
}

output "arn" {
  description = "Returns the ARN of the object"
  value       = aws_s3_object.this.arn
}

output "key" {
  description = "Returns the key of the object"
  value       = aws_s3_object.this.key
}

output "bucket" {
  description = "Returns the name of the bucket that holds the object"
  value       = aws_s3_object.this.bucket
}

# --- resource-specific outputs below this line ---

output "etag" {
  description = "Returns the ETag of the object"
  value       = aws_s3_object.this.etag
}

output "version_id" {
  description = "Returns the version of the object (null when the bucket is not versioned)"
  value       = aws_s3_object.this.version_id
}

output "checksums" {
  description = "Returns the checksums S3 computed for the object, by algorithm"
  value = {
    crc32     = aws_s3_object.this.checksum_crc32
    crc32c    = aws_s3_object.this.checksum_crc32c
    crc64nvme = aws_s3_object.this.checksum_crc64nvme
    sha1      = aws_s3_object.this.checksum_sha1
    sha256    = aws_s3_object.this.checksum_sha256
  }
}
