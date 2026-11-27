# Changelog

All notable changes to this module are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).
This file must be updated as part of every change to this module.

## [Unreleased]

### Changed

- The README, the tfvars example, the comments and the tests describe a generic appliance, with no product, design document or task named. No behaviour changes.

### Added

- Initial release: one `aws_s3_object` per module instance, declared with a single `s3_object = each.value`.
- The key is `<env>/<userDefinedString>`, case kept, overridable with the whole key in `s3_object.key`. The key is never altered:
  preconditions reject an empty key, a key beginning with `/` and a key of more than 1024 bytes of UTF-8.
- The body is `content`, `content_base64` or `source` (at most one: a precondition enforces it); with none the object is empty, which
  with a key ending in `/` makes an empty folder, the form a folder-style layout of a bucket needs.
- Every argument of the resource is reachable through the object (headers, storage class, encryption, checksum, ACL, Object Lock,
  metadata, `force_destroy`, `region`). The object is tagged with `tags`, `s3_object.tags` and the module tag.
- Outputs `id`, `arn`, `key`, `bucket`, `etag`, `version_id` and `checksums`.
- `aws_s3_object_copy` (a copy of an object that exists) is out of scope: it is a different lifecycle, and a caller builds
  its objects from its own files.
