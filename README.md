# terraform-aws-caf-s3_object

CAF-compliant Terraform module for creating one S3 object per module instance: a file, or an empty folder (a key ending in `/`). Supports the `aws_s3_object` resource of aws provider `~> 6.68` (tested against `6.68.0`).

## Usage

### ESLZ module block (`ESLZ/s3_object.tf`)

```hcl
module "s3_object" {
  source   = "github.com/canada-ca-terraform-modules/terraform-aws-caf-s3_object.git?ref=v1.0.0"
  for_each = var.s3_objects

  userDefinedString = each.key
  env               = var.env
  s3_object         = each.value
  tags              = var.tags
}
```

Config is always a map keyed by name, so one stack can carry any number of objects. See [`ESLZ/s3_object.tfvars`](ESLZ/s3_object.tfvars) for the full set of `s3_object` object parameters.

A caller that puts a secret in `content` passes it through `sensitive()`: the plan then hides it, but the state still keeps it (the provider has no write-only body).

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.9 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | ~> 6.68 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_aws"></a> [aws](#provider\_aws) | 6.71.0 |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [aws_s3_object.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_object) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_env"></a> [env](#input\_env) | (Required) env value used in name generation | `string` | n/a | yes |
| <a name="input_s3_object"></a> [s3\_object](#input\_s3\_object) | (Required) Object describing the S3 object: its bucket and its content (see TFVars Parameters in the README). Optional `key` overrides the auto-derived key "<env>/<userDefinedString>". | `any` | `{}` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | Tags applied to all resources (merged with s3\_object.tags) | `map(string)` | `{}` | no |
| <a name="input_userDefinedString"></a> [userDefinedString](#input\_userDefinedString) | (Required) UserDefinedString part of the key of the object | `string` | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_arn"></a> [arn](#output\_arn) | Returns the ARN of the object |
| <a name="output_bucket"></a> [bucket](#output\_bucket) | Returns the name of the bucket that holds the object |
| <a name="output_checksums"></a> [checksums](#output\_checksums) | Returns the checksums S3 computed for the object, by algorithm |
| <a name="output_etag"></a> [etag](#output\_etag) | Returns the ETag of the object |
| <a name="output_id"></a> [id](#output\_id) | Returns the ID of the object (its key) |
| <a name="output_key"></a> [key](#output\_key) | Returns the key of the object |
| <a name="output_version_id"></a> [version\_id](#output\_version\_id) | Returns the version of the object (null when the bucket is not versioned) |
<!-- END_TF_DOCS -->

## TFVars Parameters

Every key of the `s3_object` object. Set at most one of `content`, `content_base64` and `source`.

| Parameter | Type | Default | Description |
| --------- | ---- | ------- | ----------- |
| `bucket` | string | n/a (required) | Name of the bucket that holds the object. |
| `key` | string | `"<env>/<userDefinedString>"` | The whole key. It is never altered; case is kept. It must not be empty, must not begin with `/` and has at most 1024 bytes of UTF-8. A key ending in `/` with no body is an empty folder. |
| `content` | string | `null` | The body as text. Shown in plans unless the caller marks it sensitive. |
| `content_base64` | string | `null` | The body in base64, for binary content. |
| `source` / `source_hash` | string | `null` | A file to upload, and a hash that uploads it again when it changes (`filemd5(...)`). |
| `etag` | string | `null` | Triggers an update when it changes. |
| `content_type`, `content_disposition`, `content_encoding`, `content_language`, `cache_control`, `website_redirect` | string | `null` | The headers of the object. |
| `metadata` | map(string) | `null` | User-defined metadata. |
| `storage_class` | string | `STANDARD` | The storage class. |
| `server_side_encryption` / `kms_key_id` / `bucket_key_enabled` | string / string / bool | the bucket's | Encryption of the object. |
| `checksum_algorithm` | string | `null` | `CRC32`, `CRC32C`, `CRC64NVME`, `SHA1` or `SHA256`. |
| `acl` | string | `null` | A canned ACL (the bucket must allow ACLs). |
| `object_lock_mode` / `object_lock_retain_until_date` / `object_lock_legal_hold_status` | string | `null` | Object Lock of the object. |
| `force_destroy` | bool | `null` | Delete every version of the object at the destroy, which a versioned bucket needs. |
| `region` | string | provider region | Region of the bucket. |
| `tags` | map(string) | `{}` | Merged with ESLZ-level tags and the module tag. |

## Scope

The module covers `aws_s3_object`. `scripts/coverage_check.sh hashicorp/aws 6.68.0 aws_s3_object .` reports `aws_s3_object_copy` as missing: it copies an object that exists, which is another lifecycle, so it is excluded. The bucket and its configuration are the `terraform-aws-caf-s3_bucket` module's.
